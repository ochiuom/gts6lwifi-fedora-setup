#!/usr/bin/env bash
# Generic llama.cpp server launcher: loads a model profile from models.d/<module>.env
# and execs llama-server. Self-locating so the repo can live anywhere / be installed anywhere.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE="${1:-qwen2.5-1.5b}"
shift || true

ENV_FILE="${HERE}/models.d/${MODULE}.env"
if [ ! -f "$ENV_FILE" ]; then
  echo "Unknown model module: $MODULE ($ENV_FILE not found)" >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

MODEL_PATH="${MODEL_DIR}/${MODEL_FILE}"
[ -f "$MODEL_PATH" ] || { echo "Missing model: $MODEL_PATH" >&2; exit 1; }

if command -v llama-server >/dev/null 2>&1; then
  SERVER_BIN=(llama-server)
elif command -v llama >/dev/null 2>&1; then
  SERVER_BIN=(llama server)
else
  echo "llama-server not found in PATH (install llama-cpp)" >&2
  exit 1
fi

# NOTE: --flash-attn on and --cache-type-v q8_0 break on llama-cpp b6153 (aarch64 here);
# keep them out until re-tested.
exec "${SERVER_BIN[@]}" \
  -m "$MODEL_PATH" \
  --host "$HOST" \
  --port "$PORT" \
  -c "$CTX_SIZE" \
  -np 1 \
  -t "$THREADS" \
  -tb "$BATCH_THREADS" \
  -b 1024 \
  -ub 512 \
  --jinja \
  "$@"
