# Sangam face-similarity service

Small FastAPI service that compares two face images with `DeepFace.verify`.
It is intentionally separate from the NestJS API so it can be demonstrated and
integrated independently.

## Requirements

- Windows 10 or 11
- 64-bit Python **3.11**
- Internet access during the first model download
- Two clear face images for testing

Use Python 3.11 even if a newer Python is installed. TensorFlow/DeepFace wheels
are generally less troublesome on Windows with 3.11 than with brand-new Python
releases.

## Windows setup (PowerShell)

```powershell
cd "C:\Users\Akshit joshi\OneDrive\Desktop\Internal-hackathon\matching-service"

py -3.11 -m venv .venv
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\.venv\Scripts\Activate.ps1

python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

If `python --version` already reports Python 3.11, the environment can also be
created with the standard command:

```powershell
python -m venv .venv
```

Start the API:

```powershell
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

The startup process pre-loads the face-recognition model and prints:

```text
Sangam face-similarity API ready: http://127.0.0.1:8000
Swagger UI: http://127.0.0.1:8000/docs
```

Stop it with `Ctrl+C`.

> **Run this service once well before the hackathon demo.** DeepFace downloads
> model weights on first use, so the first startup needs internet access and can
> take several minutes. Do not wait until immediately before the presentation.

## Verify locally before connecting Flutter

With the virtual environment active:

```powershell
python compare_local.py "C:\path\person-a.jpg" "C:\path\person-b.jpg"
```

The script warms the same model, compares the two paths, and prints the API-style
JSON result.

## Live Swagger demo

1. Start Uvicorn.
2. Open <http://127.0.0.1:8000/docs>.
3. Expand `POST /compare`.
4. Select one file for `image1` and another for `image2`.
5. Click **Execute**.

No Flutter or NestJS process is required for this demo.

## Endpoints

### `GET /health`

```json
{
  "status": "ok",
  "model_ready": true,
  "model": "SFace",
  "detector": "opencv",
  "distance_metric": "cosine"
}
```

### `POST /compare`

Send `multipart/form-data` with fields named exactly `image1` and `image2`.

Example from PowerShell using the real `curl.exe` executable:

```powershell
curl.exe -X POST "http://127.0.0.1:8000/compare" `
  -F "image1=@C:\path\person-a.jpg" `
  -F "image2=@C:\path\person-b.jpg"
```

Successful response:

```json
{
  "similarity": 87.42,
  "distance": 0.149321,
  "match": true,
  "threshold": 0.593,
  "model": "SFace"
}
```

Input error response (`HTTP 400`):

```json
{
  "error": "no_face_detected",
  "message": "No face could be detected in one or both images. Use clear, front-facing photos."
}
```

Unreadable files, empty uploads, non-image content, files above 10 MB, and images
without detectable faces are rejected without crashing the server.

## Similarity score

DeepFace makes the actual `match` decision by comparing its raw distance with
the model-specific threshold. Lower distance means more similar.

For presentation, this service converts the distance to a 0-100 score:

- `100` means extremely close embeddings.
- `50` is anchored at DeepFace's match threshold.
- Below `50` means the distance is outside that threshold.

The score is an intuitive ranking aid, **not a probability or proof of
identity**. Sangam must keep authorized human verification before reunification.

## Flutter URLs and CORS

CORS is enabled for development and Swagger testing.

- Flutter web or Windows on this PC: `http://127.0.0.1:8000`
- Android emulator: `http://10.0.2.2:8000`
- Physical Android phone: use the computer's LAN IPv4 address, for example
  `http://192.168.1.20:8000`, and allow Python/Uvicorn through Windows Firewall.

For a physical phone, both devices must be on the same network. USB tethering
can also work when the phone can reach the computer's tethering IP.

## Configuration

Defaults are selected for a small Windows demo machine:

- Model: `SFace`
- Detector: `opencv`
- Metric: `cosine`
- Upload limit: 10 MB per image

They can be overridden before starting Uvicorn:

```powershell
$env:DEEPFACE_MODEL = "Facenet512"
$env:DEEPFACE_DETECTOR = "opencv"
$env:MAX_UPLOAD_BYTES = "10485760"
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

Changing the model may trigger another weight download and will use a different
distance threshold. Warm up and test the exact configuration before the demo.

## Production notes

This is a hackathon-sized service. Before handling real citizen data, add:

- Authentication between NestJS and this service
- HTTPS and strict production CORS origins
- Request rate limits and queue-backed inference
- Encrypted object storage instead of retaining uploads here
- Consent, retention, deletion, and audit policies
- Multiple-image evaluation and anti-spoofing
- Human verification for every proposed match

Uploaded bytes are decoded in memory and are not saved by this service.
