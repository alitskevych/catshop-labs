# ── build stage: the full image has gcc and headers, in case a package must compile ──
FROM python:3.12.16-trixie AS build

# Everything we install lands in one folder, so the next stage copies one folder.
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Dependencies change rarely, so they come first and stay cached.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ── runtime stage: slim, no compiler; only the venv and the code come across ──
FROM python:3.12.16-slim-trixie

# An unprivileged user, and the counter's folder owned by it, in one layer.
RUN useradd --system --uid 10001 --no-create-home app \
 && mkdir /data \
 && chown app:app /data

COPY --from=build /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

WORKDIR /app
# The code changes often, so it comes last.
COPY app.py .

USER app

# Documentation only: the port is published by `docker run -p`.
EXPOSE 8080

# PID 1 ignores SIGTERM unless the app handles it; Python handles SIGINT (Ctrl+C).
STOPSIGNAL SIGINT

CMD ["python", "app.py"]
