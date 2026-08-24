from __future__ import annotations

import asyncio
import logging
import os
import sys
from contextlib import asynccontextmanager
from typing import Any, AsyncIterator

# DeepFace logs emoji while downloading model weights. Legacy Windows consoles use a
# non-UTF-8 encoding by default and otherwise crash before the download can begin.
if os.name == "nt":
    for stream in (sys.stdout, sys.stderr):
        reconfigure = getattr(stream, "reconfigure", None)
        if callable(reconfigure):
            reconfigure(encoding="utf-8", errors="replace")

import cv2
import numpy as np
from deepface import DeepFace
from fastapi import FastAPI, File, Request, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

MODEL_NAME = os.getenv("DEEPFACE_MODEL", "SFace")
DETECTOR_BACKEND = os.getenv("DEEPFACE_DETECTOR", "opencv")
DISTANCE_METRIC = os.getenv("DEEPFACE_DISTANCE_METRIC", "cosine")
MAX_UPLOAD_BYTES = int(os.getenv("MAX_UPLOAD_BYTES", str(10 * 1024 * 1024)))
LOCAL_URL = os.getenv("LOCAL_URL", "http://127.0.0.1:8000")

logger = logging.getLogger("sangam.face_similarity")
inference_lock = asyncio.Lock()


class CompareResponse(BaseModel):
    similarity: float = Field(description="Intuitive 0-100 score; not a probability")
    distance: float = Field(description="Raw DeepFace distance; lower is more similar")
    match: bool
    threshold: float
    model: str


class ClientImageError(Exception):
    def __init__(self, code: str, message: str) -> None:
        super().__init__(message)
        self.code = code
        self.message = message


def warm_up_model() -> None:
    """Load model weights during startup instead of on the first comparison."""
    DeepFace.build_model(MODEL_NAME)


def distance_to_similarity(distance: float, threshold: float) -> float:
    """Map cosine distance to 0-100 while anchoring the match threshold at 50."""
    distance = max(0.0, float(distance))
    threshold = max(0.000001, float(threshold))

    if distance <= threshold:
        score = 50.0 + 50.0 * (1.0 - distance / threshold)
    else:
        cosine_max = 2.0
        remaining_range = max(0.000001, cosine_max - threshold)
        score = 50.0 * (1.0 - (distance - threshold) / remaining_range)

    return round(max(0.0, min(100.0, score)), 2)


def _is_face_detection_error(error: Exception) -> bool:
    indicators = (
        "face could not be detected",
        "face cannot be detected",
        "no face",
        "extracting faces",
        "imgnotfound",
    )
    current: BaseException | None = error
    seen: set[int] = set()
    while current is not None and id(current) not in seen:
        seen.add(id(current))
        message = str(current).lower()
        if type(current).__name__ == "FaceNotDetected" or any(
            indicator in message for indicator in indicators
        ):
            return True
        current = current.__cause__ or current.__context__
    return False


def compare_face_images(image1: Any, image2: Any) -> CompareResponse:
    """Compare image paths or decoded OpenCV arrays using DeepFace.verify."""
    try:
        result = DeepFace.verify(
            img1_path=image1,
            img2_path=image2,
            model_name=MODEL_NAME,
            detector_backend=DETECTOR_BACKEND,
            distance_metric=DISTANCE_METRIC,
            enforce_detection=True,
            align=True,
            silent=True,
        )
    except Exception as error:
        if _is_face_detection_error(error):
            raise ClientImageError(
                "no_face_detected",
                "No face could be detected in one or both images. Use clear, front-facing photos.",
            ) from error
        raise

    distance = float(result["distance"])
    threshold = float(result["threshold"])
    return CompareResponse(
        similarity=distance_to_similarity(distance, threshold),
        distance=round(distance, 6),
        match=bool(result["verified"]),
        threshold=round(threshold, 6),
        model=str(result.get("model", MODEL_NAME)),
    )


async def decode_upload(upload: UploadFile, label: str) -> np.ndarray[Any, Any]:
    if upload.content_type and not upload.content_type.startswith("image/"):
        raise ClientImageError(
            "unsupported_file_type",
            f"{label} must be an image file.",
        )

    data = await upload.read(MAX_UPLOAD_BYTES + 1)
    await upload.close()
    if not data:
        raise ClientImageError("empty_file", f"{label} is empty.")
    if len(data) > MAX_UPLOAD_BYTES:
        max_mb = MAX_UPLOAD_BYTES // (1024 * 1024)
        raise ClientImageError(
            "file_too_large",
            f"{label} is too large. Maximum size is {max_mb} MB.",
        )

    encoded = np.frombuffer(data, dtype=np.uint8)
    decoded = cv2.imdecode(encoded, cv2.IMREAD_COLOR)
    if decoded is None or decoded.size == 0:
        raise ClientImageError(
            "unreadable_image",
            f"{label} is not a readable JPEG, PNG, or WebP image.",
        )
    return decoded


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    app.state.model_ready = False
    print(f"Loading DeepFace model '{MODEL_NAME}'...")
    await asyncio.to_thread(warm_up_model)
    app.state.model_ready = True
    print(f"Sangam face-similarity API ready: {LOCAL_URL}")
    print(f"Swagger UI: {LOCAL_URL}/docs")
    yield


app = FastAPI(
    title="Sangam Face Similarity API",
    description="Compares two uploaded face images with DeepFace.",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
)


@app.exception_handler(ClientImageError)
async def client_image_error_handler(
    _request: Request, error: ClientImageError
) -> JSONResponse:
    return JSONResponse(
        status_code=400,
        content={"error": error.code, "message": error.message},
    )


@app.exception_handler(Exception)
async def unexpected_error_handler(_request: Request, error: Exception) -> JSONResponse:
    logger.exception("Face comparison failed", exc_info=error)
    return JSONResponse(
        status_code=500,
        content={
            "error": "comparison_failed",
            "message": "Face comparison failed. Check the server log and try again.",
        },
    )


@app.get("/health", tags=["system"])
async def health(request: Request) -> dict[str, Any]:
    return {
        "status": "ok" if request.app.state.model_ready else "warming_up",
        "model_ready": bool(request.app.state.model_ready),
        "model": MODEL_NAME,
        "detector": DETECTOR_BACKEND,
        "distance_metric": DISTANCE_METRIC,
    }


@app.post("/compare", response_model=CompareResponse, tags=["comparison"])
async def compare(
    image1: UploadFile = File(description="First face image"),
    image2: UploadFile = File(description="Second face image"),
) -> CompareResponse:
    decoded1, decoded2 = await asyncio.gather(
        decode_upload(image1, "image1"),
        decode_upload(image2, "image2"),
    )

    # Serialize inference for predictable memory use on a Windows demo laptop.
    async with inference_lock:
        return await asyncio.to_thread(compare_face_images, decoded1, decoded2)
