FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    MALLOC_ARENA_MAX=2 \
    PORT=10000 \
    TIMEZONE=Asia/Ho_Chi_Minh \
    HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    fonts-dejavu-core \
    fonts-liberation \
    ca-certificates \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 user

WORKDIR /app

COPY studio_bundle.json /tmp/studio_bundle.json
RUN python -c "import json, pathlib; [((pathlib.Path('/app')/k).parent.mkdir(parents=True, exist_ok=True), (pathlib.Path('/app')/k).write_text(v, encoding='utf-8')) for k,v in json.load(open('/tmp/studio_bundle.json', encoding='utf-8')).items()]" && \
    rm /tmp/studio_bundle.json && \
    pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir . && \
    mkdir -p /app/data /app/output && \
    chown -R user:user /app

USER user

EXPOSE 10000

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-10000} --proxy-headers --forwarded-allow-ips='*'"]
