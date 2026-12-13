#!/usr/bin/env bash
set -euo pipefail
# Backup publishable local configs from tablet (NO firmware blobs, NO secrets).
TS=$(date +%Y%m%d-%H%M%S)
OUT="${1:-$PWD/backups/tablet-config-$TS}"
mkdir -p "$OUT"
tar -czf "$OUT/audio-configs.tar.gz" \
  /usr/local/share/tabs6/ucm2 \
  /usr/share/alsa/ucm2/Qualcomm/sm8150 \
  /usr/share/alsa/ucm2/conf.d/sm8250 \
  /etc/wireplumber/wireplumber.conf.d \
  /etc/modules-load.d/gts6lwifi-audio.conf \
  /usr/local/bin/tabs6-desktop-patches.py 2>/dev/null || true
uname -a > "$OUT/uname.txt"
cat /proc/cmdline > "$OUT/cmdline.txt" 2>/dev/null || true
lsblk -f > "$OUT/lsblk.txt" 2>/dev/null || true
find /lib/modules/$(uname -r) -maxdepth 2 -type f | sort > "$OUT/modules-list.txt" 2>/dev/null || true
echo "backup: $OUT"
ls -lh "$OUT"
