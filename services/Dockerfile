FROM python:3.12-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY app.py /app/app.py

USER 65534:65534

CMD ["python", "/app/app.py"]