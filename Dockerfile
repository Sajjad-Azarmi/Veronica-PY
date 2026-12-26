FROM python:3.12-slim AS builder

LABEL org.opencontainer.image.version="1.2.5" \
      org.opencontainer.image.source="github.com/azarmi/veronica-py"

ENV PYTHONDONTWRITEBYITECODE=1 \
    PYTHONUNBAFFERD=1 \
    PIP-NO-CACHE-DIR=1

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir --target=/install -r requirements.txt





FROM python:3.12-slim AS production

LABEL org.opencontainer.image.version="1.2.5" \
      org.opencontainer.image.source="github.com/azarmi/veronica-py"

ENV PYTHONDONTWRITEBYITECODE=1 \
    PYTHONUNBAFFERD=1 \
    PYTHONPATH="/install:/app" \
    PATH="/install/bin:$PATH"

WORKDIR /app

RUN groupadd --system appgroup && useradd --system --gid appgroup --create-home appuser

COPY --from=Builder --chown=appuser:appgroup /install /install

COPY --chown=appuser:appgroup . /app

USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 CMD [ "wget", "localhost:8000/healthy"]

CMD [ "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "80000" ]
