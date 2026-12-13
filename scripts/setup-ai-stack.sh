#!/usr/bin/env bash
# Install the local AI stack from this repo into user locations.
# Idempotent. Does NOT download the model automatically (prints instructions).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AI_HOME="${AI_HOME:-$HOME/llama-qwen}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
UNIT_DIR="${UNIT_DIR:-$HOME/.config/systemd/user}"
MODEL_DIR="${MODEL_DIR:-/var/lib/llama-models}"
SAGE_ENV="${SAGE_ENV:-$HOME/miniforge3/envs/sage}"

echo "== arch check =="
arch="$(uname -m)"
echo "  arch: $arch"
if [ "$arch" != "aarch64" ]; then
  echo "  note: tuned for aarch64; continuing on $arch" >&2
fi

echo "== llama-server present? =="
if command -v llama-server >/dev/null 2>&1; then
  echo "  found: $(command -v llama-server)"
else
  echo "  NOT found. Install with: sudo dnf install -y llama-cpp" >&2
fi

echo "== install launcher scripts -> $AI_HOME =="
mkdir -p "$AI_HOME/models.d"
install -m 0755 "$ROOT/ai/llama-qwen/llama-server-run.sh" "$AI_HOME/llama-server-run.sh"
install -m 0755 "$ROOT/ai/llama-qwen/llama-qwen-server.sh" "$AI_HOME/llama-qwen-server.sh"
install -m 0644 "$ROOT/ai/llama-qwen/models.d/qwen2.5-1.5b.env" "$AI_HOME/models.d/qwen2.5-1.5b.env"
echo "  done"

echo "== install agent -> $BIN_DIR/qwen-agent =="
mkdir -p "$BIN_DIR"
install -m 0755 "$ROOT/ai/agent/qwen-agent" "$BIN_DIR/qwen-agent"
echo "  done"

echo "== install systemd --user unit -> $UNIT_DIR =="
mkdir -p "$UNIT_DIR"
install -m 0644 "$ROOT/ai/systemd/llama-qwen.service" "$UNIT_DIR/llama-qwen.service"
echo "  done"
echo "  enable:  systemctl --user daemon-reload && systemctl --user enable --now llama-qwen.service"

echo "== model =="
if [ -f "$MODEL_DIR/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf" ]; then
  echo "  present: $MODEL_DIR/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf"
else
  echo "  MISSING. Put the GGUF at: $MODEL_DIR/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf"
  echo "  source (verify checksum): https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF"
  echo "  create dir if needed: sudo install -d -m 0755 $MODEL_DIR"
fi

echo "== sage env (agent run_python) =="
if [ -x "$SAGE_ENV/bin/python" ]; then
  echo "  present: $SAGE_ENV/bin/python"
else
  echo "  not found ($SAGE_ENV). Set SAGE_ENV=... or the agent falls back to python3." >&2
fi

echo "== optional python extras for read_doc/extract/pptx =="
echo "  $SAGE_ENV/bin/pip install pymupdf python-docx python-pptx  # if desired"
