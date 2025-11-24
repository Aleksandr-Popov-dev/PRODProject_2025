FROM python:3.11-slim

WORKDIR /app

# Копируем из backend/
COPY requirements.txt .
COPY app/ ./app/
COPY ssl/ ./ssl/

RUN pip install --no-cache-dir -r requirements.txt

WORKDIR /app/app

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--ssl-keyfile", "/app/ssl/privkey.pem", "--ssl-certfile", "/app/ssl/fullchain.pem"]