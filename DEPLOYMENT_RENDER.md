# Render deployment: Python face service

This service deploys as a Render Docker web service from this repository. The Blueprint explicitly selects the Free plan for this demo; Free web services spin down after 15 minutes idle and can take about one minute to wake. render.yaml configures the service, HTTP health check, production mode, and a secret API key prompt. The Docker build installs pinned Python dependencies and fetches the SFace ONNX weight from the OpenCV Zoo model mirror, verifying its SHA-256 before the image is built. No model weights or secrets are committed to Git.

## Deploy

1. Push this repository to GitHub.
2. In Render, choose **New â†’ Blueprint** and connect this repository. Render reads render.yaml; confirm the service mashcod-python-face-service and deploy.
3. When prompted for SERVICE_API_KEY, enter a new high-entropy random value. Save it securely; configure the exact same value in the Java backend Render service as FACE_SERVICE_API_KEY.
4. Wait for the Docker build and deploy to finish. The health check is GET /health; confirm https://<python-service>.onrender.com/health returns {"status":"UP","service":"mashcod-face-verification"}.
5. In the Java backend Render service, set FACE_SERVICE_BASE_URL to https://<python-service>.onrender.com (origin only; Java appends /api/v1/face-service/...) and FACE_SERVICE_API_KEY to the same key entered above. Redeploy the Java service.

Render can also create a regular Docker Web Service from this repo using the root Dockerfile; use /health as its health check and set APP_ENV=production, LOG_LEVEL=INFO, and SERVICE_API_KEY in its environment.

## Runtime settings

SERVICE_API_KEY is required in production; the app reads Render environment variables through Pydantic Settings and refuses to start in production with the development default. Java sends this value as X-API-Key. Face endpoints are service-to-service; do not expose the key to the browser or a VITE_ variable.

The image download is pinned by checksum to the OpenCV Zoo SFace model. Keep the checksum check in the Docker build. The Haar cascade comes from the installed OpenCV package. The app does not use Neon.

The current texture-based PAD/liveness check is explicitly demo-grade and is not a reliable anti-spoofing system. Do not use this demo configuration for real attendance or high-stakes identity decisions.
