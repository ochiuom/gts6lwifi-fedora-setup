#!/usr/bin/env bash
# Install the W9021 module and flash the DTB on the Tab S6, keeping a fallback entry.
#
#   ./install-spen-tablet.sh [KO] [DTB] [--no-reboot]
#   defaults: /tmp/gts7fe_w9021.ko  /tmp/sm8150-samsung-gts6lwifi.dtb
#
# Writes module -> /lib/modules/$(uname -r)/... , DTB -> /dev/sda27 (ESP),
# backs up current DTB as sm8150-prev.dtb + loader entry fedora-prev.conf, reboots.
set -euo pipefail

KO_SRC="/tmp/gts7fe_w9021.ko"
DTB_SRC="/tmp/sm8150-samsung-gts6lwifi.dtb"
REBOOT=1
for a in "$@"; do
  case "$a" in
    --no-reboot) REBOOT=0 ;;
    *) if [ -z "${_ko:-}" ]; then _ko="$a"; elif [ -z "${_dtb:-}" ]; then _dtb="$a"; fi ;;
  esac
done
[ -n "${_ko:-}" ]  && KO_SRC="$_ko"
[ -n "${_dtb:-}" ] && DTB_SRC="$_dtb"

KVER="${KVER:-$(uname -r)}"
[ -f "$KO_SRC" ]  || { echo "Missing module: $KO_SRC"  >&2; exit 1; }
[ -f "$DTB_SRC" ] || { echo "Missing DTB: $DTB_SRC"    >&2; exit 1; }
[ -d "/lib/modules/$KVER" ] || { echo "No /lib/modules/$KVER" >&2; exit 1; }

echo "== module -> /lib/modules/$KVER =="
install -D -m644 "$KO_SRC" "/lib/modules/$KVER/kernel/drivers/input/touchscreen/gts7fe_w9021.ko"
depmod -a "$KVER"

echo "== DTB -> ESP (/dev/sda27), with fallback =="
mkdir -p /mnt/esp
L=$(losetup -f --show /dev/sda27)
cleanup() { umount /mnt/esp 2>/dev/null || true; losetup -d "$L" 2>/dev/null || true; }
trap cleanup EXIT
mount "$L" /mnt/esp

if [ -f /mnt/esp/sm8150-samsung-gts6lwifi.dtb ]; then
  cp -f /mnt/esp/sm8150-samsung-gts6lwifi.dtb /mnt/esp/sm8150-prev.dtb
fi
if [ -f /mnt/esp/loader/entries/fedora.conf ]; then
  sed 's|^title .*|title   Fedora 44 (previous DTB)|; s|^devicetree .*|devicetree /sm8150-prev.dtb|' \
    /mnt/esp/loader/entries/fedora.conf > /mnt/esp/loader/entries/fedora-prev.conf
fi
cp -f "$DTB_SRC" /mnt/esp/sm8150-samsung-gts6lwifi.dtb
md5sum /mnt/esp/sm8150-samsung-gts6lwifi.dtb /mnt/esp/sm8150-prev.dtb 2>/dev/null || true
sync

# Unmount + detach now (do NOT rely on the EXIT trap surviving a reboot).
cleanup
trap - EXIT
rm -f "$KO_SRC" "$DTB_SRC" 2>/dev/null || true

if [ "$REBOOT" -eq 1 ]; then
  systemctl reboot
else
  echo "Done (not rebooting). Reboot to load the new DTB."
fi
