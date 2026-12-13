# Use uv only while building; the application image stays on the existing Python base.
FROM python:3.14-alpine

# Copy a specific uv release so the lockfile is installed consistently.
COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /uvx /bin/

WORKDIR /app

# Keep dependencies in a cached layer and reject an absent or stale lockfile.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-install-project

COPY . .
RUN uv sync --locked

ENV PATH="/app/.venv/bin:$PATH"

EXPOSE 8080

CMD [ "python", "-m", "narrowcast_content.waitress_server"]
