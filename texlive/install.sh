#!/usr/bin/env bash
# Install the Fedora TeX Live set defined in packages-fedora.txt.
# Idempotent: dnf skips anything already installed. Safe to re-run.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKGS_FILE="${HERE}/packages-fedora.txt"
[ -f "$PKGS_FILE" ] || { echo "missing $PKGS_FILE" >&2; exit 1; }

mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "$PKGS_FILE")
echo "Installing ${#PKGS[@]} package specs (collections dedupe the leaves)..."

sudo dnf install --skip-unavailable -y "${PKGS[@]}"

echo
echo "Done. Verify with:  ${HERE}/verify.sh"
echo "To see what was skipped:  re-run and grep for 'No match' / 'skipped'."
