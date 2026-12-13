#!/usr/bin/env bash
set -euo pipefail
# Add kernel/bootloader/firmware excludes to /etc/dnf/dnf.conf (idempotent).
if [[ ${EUID:-$(id -u)} -ne 0 ]]; then echo "run as root" >&2; exit 1; fi
CONF=/etc/dnf/dnf.conf
LINE='exclude=kernel* linux-firmware* systemd-boot* grub2* shim*'
touch "$CONF"
if grep -q '^exclude=' "$CONF"; then
  echo "exclude= line already present in $CONF (review manually):"
  grep '^exclude=' "$CONF"
else
  printf '\n%s\n' "$LINE" >> "$CONF"
  echo "added: $LINE"
fi
