#!/usr/bin/env bash
# Create the 'sage' conda-forge env and add ROOT + agent extras. Idempotent.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAMBA_ROOT="${MAMBA_ROOT_PREFIX:-$HOME/miniforge3}"
export MAMBA_ROOT_PREFIX="$MAMBA_ROOT"
MAMBA="$MAMBA_ROOT/bin/mamba"
ENV_NAME="${SAGE_ENV_NAME:-sage}"
PKGS_FILE="${HERE}/envs/sage.txt"

[ -x "$MAMBA" ] || { echo "mamba not found at $MAMBA (run install-miniforge.sh)" >&2; exit 1; }
[ -f "$PKGS_FILE" ] || { echo "missing $PKGS_FILE" >&2; exit 1; }

mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "$PKGS_FILE")

if "$MAMBA" env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
  echo "env '$ENV_NAME' exists -> installing/updating packages"
  "$MAMBA" install -y -n "$ENV_NAME" -c conda-forge "${PKGS[@]}"
else
  echo "creating env '$ENV_NAME' (this takes a while; sage is large)"
  "$MAMBA" create -y -n "$ENV_NAME" -c conda-forge "${PKGS[@]}"
fi

PY="$MAMBA_ROOT/envs/$ENV_NAME/bin/python"
echo "== versions =="
"$MAMBA_ROOT/envs/$ENV_NAME/bin/sage" --version 2>/dev/null || echo "sage: (not on PATH yet)"
"$PY" -c "import sys; print('python', sys.version.split()[0])"
"$PY" - <<'PY'
mods = {"fitz": "pymupdf", "docx": "python-docx", "pptx": "python-pptx"}
for mod, name in mods.items():
    try:
        __import__(mod); print(f"ok: {name}")
    except Exception as e:
        print(f"MISSING: {name} ({e})")
PY
echo
echo "Use it:  mamba activate $ENV_NAME   (or: $PY your_script.py)"
echo "qwen-agent run_python default uses: $PY"
