#!/usr/bin/env bash
# Install GUI/desktop packages one-by-one so missing ones don't abort the run.
# Reads packages/gui/packages.txt (one package per line, '#' comments allowed).
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKGS_FILE="${HERE}/packages.txt"
[ -f "$PKGS_FILE" ] || { echo "missing $PKGS_FILE" >&2; exit 1; }

mapfile -t DNF_PKGS < <(grep -vE '^\s*(#|$)' "$PKGS_FILE")

echo "=== Installing ${#DNF_PKGS[@]} GUI packages ==="
INSTALLED_OK=()
SKIPPED_PKGS=()

for pkg in "${DNF_PKGS[@]}"; do
  if sudo dnf install -y "$pkg"; then
    echo "OK: $pkg"
    INSTALLED_OK+=("$pkg")
  else
    echo "SKIP/UNAVAILABLE: $pkg"
    SKIPPED_PKGS+=("$pkg")
  fi
done

# Re-apply the Tab S6 udev hide rule if present (hide Android partitions from udisks).
if [ -f /etc/udev/rules.d/99-hide-android-partitions.rules ]; then
  sudo udevadm control --reload-rules && sudo udevadm trigger --subsystem-match=block || true
fi

echo "=== Summary ==="
echo "Installed (${#INSTALLED_OK[@]}): ${INSTALLED_OK[*]:-none}"
echo "Skipped/Unavailable (${#SKIPPED_PKGS[@]}): ${SKIPPED_PKGS[*]:-none}"
