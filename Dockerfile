# Production-ready Dockerfile for Dalal Platform
FROM python:3.11-slim-bullseye

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8080 \
    DJANGO_SETTINGS_MODULE=dalal_project.settings \
    USE_WEBSOCKETS=false \
    PYTHONPATH=/app

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --upgrade pip && \
    pip install -r requirements.txt

# Copy application files - only copy what exists
COPY manage.py /app/
COPY run_server.py /app/
COPY entrypoint.sh /app/

# Copy directories if they exist
# Using wildcard pattern to safely copy only if directories exist
COPY dalal_project/ /app/dalal_project/ 2>/dev/null || true
COPY properties/ /app/properties/ 2>/dev/null || true
COPY templates/ /app/templates/ 2>/dev/null || true
COPY static/ /app/static/ 2>/dev/null || true

# Create necessary directories
RUN mkdir -p /app/static /app/staticfiles /app/logs /app/media /app/locale

# Verify Django installation
RUN python -c "import django; print(f'Django {django.__version__} OK')"

# Collect static files at build time (non-fatal)
RUN python manage.py collectstatic --noinput --clear || true

EXPOSE 8080

ENTRYPOINT ["./entrypoint.sh"]
