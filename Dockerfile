# Agent Verifier on Render (or any host that runs a Dockerfile).
FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /app

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY app ./app
COPY static ./static
COPY scenarios ./scenarios
COPY scripts ./scripts
COPY study ./study
COPY seed ./seed

# The agents' code is tested inside this container (Render can't run Docker inside Docker),
# by a user with no write access to the app itself.
RUN useradd --create-home runner && mkdir -p /app/data && chown runner /app/data
USER runner

ENV SANDBOX=local DATA_DIR=/app/data
# Render sets PORT (10000 by default). One worker: runs are kept in memory.
CMD ["sh", "-c", "exec python -m uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-10000} --timeout-keep-alive 100"]
