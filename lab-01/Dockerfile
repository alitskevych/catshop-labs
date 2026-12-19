FROM python:3.12.16-slim-trixie

WORKDIR /app

# Dependencies change rarely, so they come first and stay cached.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# The code changes often, so it comes last.
COPY app.py .

# Documentation only: the port is published by `docker run -p`.
EXPOSE 8080

# PID 1 ignores SIGTERM unless the app handles it; Python handles SIGINT (Ctrl+C).
STOPSIGNAL SIGINT

CMD ["python", "app.py"]
