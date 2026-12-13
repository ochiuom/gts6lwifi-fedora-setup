#!/usr/bin/env bash
set -euo pipefail
# Read-only verification snapshot for gts6lwifi Fedora bring-up.

echo "== system =="
uname -a || true
echo "== cmdline =="
cat /proc/cmdline || true
echo "== session =="
loginctl 2>/dev/null || true
ls -ld /run/user/1000 2>/dev/null || echo "no /run/user/1000"
echo "== drm =="
ls -l /dev/dri 2>/dev/null || true
echo "== audio =="
cat /proc/asound/cards 2>/dev/null || true
wpctl status 2>/dev/null | sed -n '/Sinks/,/Sources/p' || true
echo "== network =="
nmcli device 2>/dev/null || true
ip -br a 2>/dev/null || true
echo "== usb =="
for r in /sys/class/usb_role/*/role; do [ -e "$r" ] && echo "role: $(cat "$r") ($r)"; done || true
[ -e /sys/class/udc/a600000.usb/state ] && echo "udc: $(cat /sys/class/udc/a600000.usb/state)" || true
echo "== block =="
lsblk -f 2>/dev/null || true
echo "== services =="
systemctl is-active sshd NetworkManager bluetooth tailscaled 2>/dev/null || true
echo "== dnf exclude =="
grep '^exclude=' /etc/dnf/dnf.conf 2>/dev/null || echo "no exclude line"
