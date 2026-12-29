FROM python:3.13-slim
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
COPY backend/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r requirements.txt && useradd --create-home --uid 10001 portfolio && mkdir /data && chown portfolio:portfolio /data
COPY backend /app/backend
USER portfolio
EXPOSE 8000
CMD ["sh", "-c", "exec uvicorn backend.deploy:create_deploy_app --factory --host 0.0.0.0 --port ${PORT:-8000}"]
