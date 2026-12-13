#!/usr/bin/env bash
set -euo pipefail

# Apply Tab S6 gts6lwifi audio config (UCM2 + WirePlumber S16LE + module load).
# Run as root on the tablet. Review before running.

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
  echo "run as root" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LONGNAME="${LONGNAME:-MicrosoftCorporation-TabS6-gts6l-SurfaceDuo.conf}"
UCM_DST="/usr/share/alsa/ucm2/Qualcomm/sm8150"
UCM_CONF="/usr/share/alsa/ucm2/conf.d/sm8250"
STASH="/usr/local/share/tabs6/ucm2"

install -d -m 0755 "$UCM_DST" "$UCM_CONF" "$STASH" /etc/wireplumber/wireplumber.conf.d /etc/modules-load.d

install -m 0644 "$ROOT/configs/alsa-ucm2/HiFi.conf" "$STASH/HiFi.conf"
install -m 0644 "$ROOT/configs/alsa-ucm2/MicrosoftCorporation-TabS6-gts6l-SurfaceDuo.conf" "$STASH/$LONGNAME"
cp -f "$STASH/HiFi.conf" "$STASH/$LONGNAME" "$UCM_DST/"
chmod 0644 "$UCM_DST/HiFi.conf" "$UCM_DST/$LONGNAME"

rm -f "$UCM_CONF/Samsung-TabS6WIFI-gts6lwifi-MTP.conf"
ln -sf "../../Qualcomm/sm8150/$LONGNAME" "$UCM_CONF/$LONGNAME"

install -m 0644 "$ROOT/configs/wireplumber/51-tabs6-audio.conf" /etc/wireplumber/wireplumber.conf.d/51-tabs6-audio.conf
install -m 0644 "$ROOT/configs/modules-load.d/gts6lwifi-audio.conf" /etc/modules-load.d/gts6lwifi-audio.conf

echo "Installed UCM2/WirePlumber/module-load config for: $LONGNAME"
echo "Restart user audio: sudo -u tabs6 XDG_RUNTIME_DIR=/run/user/1000 systemctl --user restart wireplumber pipewire pipewire-pulse"
