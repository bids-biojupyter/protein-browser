FROM node:24-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
      make nginx libnginx-mod-http-brotli-static libnginx-mod-http-brotli-filter \
      postgresql-client ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=ghcr.io/astral-sh/uv:0.13.14 /uv /usr/local/bin/uv
RUN npm install -g pnpm@12.17.0

WORKDIR /app
COPY . .
RUN uv sync --locked && pnpm install --frozen-lockfile && NODE_ENV=production make bundle
# At start, `uv run` uses the environment built above without updating it
ENV UV_NO_SYNC=1

EXPOSE 5000
CMD ["docker/start.sh"]