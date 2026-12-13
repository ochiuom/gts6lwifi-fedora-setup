#!/usr/bin/env bash
# Install core CLI/TUI tooling from packages/cli/packages.txt (bulk, skip-unavailable).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKGS_FILE="${HERE}/packages.txt"
[ -f "$PKGS_FILE" ] || { echo "missing $PKGS_FILE" >&2; exit 1; }

mapfile -t PKGS < <(grep -vE '^\s*#' "$PKGS_FILE" | tr -s '[:space:]' '\n' | grep -vE '^$')

echo "Installing ${#PKGS[@]} CLI packages (unavailable names are skipped)..."
sudo dnf install -y --skip-unavailable "${PKGS[@]}" || true
echo "Done. Some packages may be unavailable on this Fedora/aarch64 release."
