#!/usr/bin/env bash
# Initialise mamba/conda shell integration for bash and zsh. Idempotent-ish.
set -euo pipefail

MAMBA_ROOT="${MAMBA_ROOT_PREFIX:-$HOME/miniforge3}"
export MAMBA_ROOT_PREFIX="$MAMBA_ROOT"
MAMBA="$MAMBA_ROOT/bin/mamba"
[ -x "$MAMBA" ] || { echo "mamba not found at $MAMBA (run install-miniforge.sh)" >&2; exit 1; }

echo "== init bash =="
"$MAMBA" shell init --shell bash --root-prefix="$MAMBA_ROOT"

echo "== init zsh =="
"$MAMBA" shell init --shell zsh --root-prefix="$MAMBA_ROOT"

echo "Done. Restart the shell or:  source ~/.bashrc   /   source ~/.zshrc"
