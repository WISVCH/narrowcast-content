# Use uv only while building; the application image stays on the existing Python base.
FROM python:3.14-alpine

# Copy a specific uv release so the lockfile is installed consistently.
COPY --from=ghcr.io/astral-sh/uv:0.13.14@sha256:c27ad011934a5ce853963fef628d402706dac38f6621bf9ccdae416e8fb225e8 /uv /uvx /bin/

WORKDIR /app

# Keep dependencies in a cached layer and reject an absent or stale lockfile.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-install-project

COPY . .
RUN uv sync --locked

ENV PATH="/app/.venv/bin:$PATH"

EXPOSE 8080

CMD [ "python", "-m", "narrowcast_content.waitress_server"]
