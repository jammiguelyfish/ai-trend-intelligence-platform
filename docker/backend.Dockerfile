FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential curl git \
    && rm -rf /var/lib/apt/lists/*

COPY backend/requirements.txt /app/backend/requirements.txt
# The default Linux torch wheel pulls in ~2 GB of CUDA libraries the app never
# uses; install the CPU build first so requirements.txt finds it satisfied.
RUN pip install --upgrade pip     && pip install torch==2.15.0 --index-url https://download.pytorch.org/whl/cpu     && pip install -r /app/backend/requirements.txt

COPY backend /app/backend

EXPOSE 8000
CMD ["uvicorn", "backend.app.main:app", "--host", "0.0.0.0", "--port", "8000"]
