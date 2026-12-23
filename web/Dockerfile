FROM python:3.12-slim
WORKDIR /app
ENV PYTHONUNBUFFERED=1
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd --system appuser
USER appuser
CMD ["sh", "-c", "exec gunicorn portal_app:app --bind 0.0.0.0:${PORT:-8090} --workers 2 --threads 4 --timeout 900 --access-logfile - --error-logfile -"]
