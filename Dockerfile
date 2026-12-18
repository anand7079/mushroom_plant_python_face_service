FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends libglib2.0-0 libgl1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./requirements.txt
RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt

COPY app ./app
RUN mkdir -p /app/model_files \
    && python -c "import hashlib, pathlib, urllib.request; p=pathlib.Path('/app/model_files/face_recognition_sface_2021dec.onnx'); urllib.request.urlretrieve('https://huggingface.co/opencv/opencv_zoo/resolve/main/models/face_recognition_sface/face_recognition_sface_2021dec.onnx', p); h=hashlib.sha256(p.read_bytes()).hexdigest(); expected='0ba9fbfa01b5270c96627c4ef784da859931e02f04419c829e83484087c34e79'; assert h == expected, f'SFace model checksum mismatch: {h}'"

RUN useradd --create-home --uid 10001 app \
    && chown -R app:app /app
USER 10001

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 CMD ["python", "-c", "import os, urllib.request; urllib.request.urlopen('http://127.0.0.1:' + os.environ.get('PORT', '8000') + '/health', timeout=3)"]
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
