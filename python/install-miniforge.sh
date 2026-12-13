#!/usr/bin/env bash
# Install Miniforge (conda-forge) for the current user. Idempotent.
# NOTE: keeps the installer inside the repo's .cache/ (no /tmp), per workspace rules.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${MINIFORGE_PREFIX:-$HOME/miniforge3}"

if [ -x "$PREFIX/bin/mamba" ]; then
  echo "Miniforge already present at $PREFIX"
  exit 0
fi

case "$(uname -s)" in
  Linux) ;;
  *) echo "These installers are Linux-only (this host: $(uname -s)). Aborting." >&2; exit 1 ;;
esac

ARCH="$(uname -m)"
INSTALLER="Miniforge3-Linux-${ARCH}.sh"
CACHE="${HERE}/.cache"
mkdir -p "$CACHE"
URL="https://github.com/conda-forge/miniforge/releases/latest/download/${INSTALLER}"

echo "Downloading $URL"
curl -fL -o "$CACHE/$INSTALLER" "$URL"
echo "Installing to $PREFIX"
bash "$CACHE/$INSTALLER" -b -p "$PREFIX"
rm -f "$CACHE/$INSTALLER"

echo "Installed: $("$PREFIX/bin/mamba" --version)"
echo "Next: $HERE/init-shell.sh"
