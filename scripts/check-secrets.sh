#!/usr/bin/env bash
set -euo pipefail
# Quick pre-publish scan (heuristic). Review results manually.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
echo "== tracked files =="
git ls-files 2>/dev/null || find . -type f -not -path '*/.git/*'
echo
echo "== possible secrets/blobs =="
grep -RInE '(BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|tailscale|tskey-|authkey|password\s*=|SECRET|TOKEN|bt_addr|wlan_mac|serial=)' . \
  --exclude-dir=.git --exclude='check-secrets.sh' || echo "no obvious token patterns"
echo
echo "== large/binary candidates =="
find . -type f -not -path '*/.git/*' -size +1M -ls || true
