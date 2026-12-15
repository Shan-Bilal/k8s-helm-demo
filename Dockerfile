FROM python:3.12-slim
# Apply Debian security fixes that may not yet be in the published base image.
RUN apt-get update \
    && apt-get install -y --no-install-recommends --only-upgrade \
        libc-bin libc6 libssl3t64 libzstd1 openssl openssl-provider-legacy \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
COPY requirements.txt .
RUN python -m pip install --no-cache-dir --upgrade "pip==26.3.1" "setuptools==84.2.1" \
    && python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip uninstall -y setuptools pip \
    && python -c "import flask, gunicorn"
COPY app.py .
RUN groupadd --gid 10001 appuser && useradd --uid 10001 --gid 10001 --no-create-home appuser
USER 10001:10001
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
