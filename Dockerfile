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

COPY --chmod=755 <<'EOF' /usr/local/bin/start-app
#!/bin/bash
set -e
make db_init
make system_setup

# In production mode the app does not create its tables: add the missing ones
PYTHONPATH=. uv run python -c "
import template_app.app_server
from baselayer.app import model_util, models
from baselayer.app.env import load_env
models.init_db(**load_env()[1]['database'])
model_util.create_tables()
" --config=config.yaml

# Copy the services' log files to the container's output
PYTHONPATH=. PYTHONUNBUFFERED=1 uv run python baselayer/tools/watch_logs.py &
exec make run_production
EOF

EXPOSE 5000
CMD ["start-app"]