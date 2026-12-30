FROM python:3.12-slim

WORKDIR /app

# Create a non-root user (numeric UID matches Kubernetes runAsNonRoot: true)
RUN groupadd --gid 10001 appuser && \
    useradd --uid 10001 --gid appuser --no-create-home --shell /usr/sbin/nologin appuser

# Install pinned binary dependencies first for Docker layer caching
COPY requirements.txt .
RUN pip install --no-cache-dir --only-binary :all: -r requirements.txt

# Copy only required application files (avoid copying secrets/metadata)
COPY --chown=10001:10001 config.py database.py main.py models.py ./

USER 10001

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
