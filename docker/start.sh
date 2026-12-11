#!/bin/bash
# Container start-up: the production counterpart of `make db_init && make run`.
# Needs the app configuration at /app/config.yaml.
set -e

export PYTHONPATH=$PWD
export PYTHONUNBUFFERED=1

make db_init
make system_setup

# In production mode the app does not create its tables: add the missing ones
uv run python -c "
import template_app.app_server
from baselayer.app import model_util, models
from baselayer.app.env import load_env
models.init_db(**load_env()[1]['database'])
model_util.create_tables()
" --config=config.yaml

# Copy the services' log files to the container's output
uv run python baselayer/tools/watch_logs.py &

exec make run_production
