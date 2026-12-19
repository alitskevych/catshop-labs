# ── build stage: the full image has gcc and headers, in case a package must compile ──
FROM python:3.12.16-trixie AS build

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Dependencies change rarely, so they come first and stay cached.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ── runtime stage: slim, no compiler; only the venv and the code come across ──
FROM python:3.12.16-slim-trixie

RUN useradd --system --uid 10001 --no-create-home app

COPY --from=build /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Which commit this image was built from. Baked in at build time: a version
# that can be changed without rebuilding does not say which code is running.
ARG GIT_SHA=unknown
ENV GIT_SHA=$GIT_SHA

WORKDIR /app
# The code changes often, so it comes last.
COPY app.py .

USER app
EXPOSE 8080
STOPSIGNAL SIGINT
CMD ["python", "app.py"]
