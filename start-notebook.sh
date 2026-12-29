#!/usr/bin/env bash
# Launches the Jupyter Notebook server in the background, rooted at ./notebooks,
# using the pinned SageMath 10.7 environment created by ./setup.sh.
# Safe to re-run (restarts any existing server).
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOTEBOOK_DIR="$PROJECT_DIR/notebooks"
LOG_DIR="/tmp/logs"
PORT="${JUPYTER_PORT:-8888}"
MAMBA_ROOT_PREFIX="${MAMBA_ROOT_PREFIX:-$HOME/.local/share/mamba_root}"
MICROMAMBA_BIN="${MICROMAMBA_BIN:-$HOME/.local/bin/micromamba}"
ENV_NAME="sage107"

mkdir -p "$NOTEBOOK_DIR" "$LOG_DIR"

if [ ! -x "$MICROMAMBA_BIN" ]; then
  echo "micromamba not found at $MICROMAMBA_BIN -- run ./setup.sh first." >&2
  exit 1
fi

# Stop any previously running instance.
pkill -f "jupyter-notebook" 2>/dev/null || true
sleep 1

cd "$NOTEBOOK_DIR"
nohup "$MICROMAMBA_BIN" run -r "$MAMBA_ROOT_PREFIX" -n "$ENV_NAME" jupyter notebook \
  --ip=0.0.0.0 \
  --port="$PORT" \
  --no-browser \
  --allow-root \
  --NotebookApp.token='' \
  --NotebookApp.password='' \
  --NotebookApp.allow_origin='*' \
  --NotebookApp.disable_check_xsrf=True \
  --NotebookApp.allow_remote_access=True \
  --notebook-dir="$NOTEBOOK_DIR" \
  > "$LOG_DIR/jupyter.log" 2>&1 &
disown

sleep 3
echo "==> Jupyter Notebook started, serving $NOTEBOOK_DIR on port $PORT."
echo "==> Logs: $LOG_DIR/jupyter.log"
tail -n 10 "$LOG_DIR/jupyter.log"
