from __future__ import annotations

import argparse
import json
from pathlib import Path

from main import compare_face_images, warm_up_model


def existing_image(value: str) -> Path:
    path = Path(value).expanduser().resolve()
    if not path.is_file():
        raise argparse.ArgumentTypeError(f"Image does not exist: {path}")
    return path


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Compare two local face images with Sangam's DeepFace settings."
    )
    parser.add_argument("image1", type=existing_image)
    parser.add_argument("image2", type=existing_image)
    args = parser.parse_args()

    print("Loading the face model...")
    warm_up_model()
    result = compare_face_images(str(args.image1), str(args.image2))
    print(json.dumps(result.model_dump(), indent=2))


if __name__ == "__main__":
    main()
