FROM python:3.12-slim-bookworm

# Python and application configuration
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    APP_HOST=0.0.0.0 \
    APP_PORT=8080

WORKDIR /app

# Install Python dependencies
COPY app/requirements.txt ./requirements.txt

RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY --chown=10001:10001 app/ .

# Run as non-root user
USER 10001:10001

EXPOSE 8080

CMD ["python", "app.py"]

