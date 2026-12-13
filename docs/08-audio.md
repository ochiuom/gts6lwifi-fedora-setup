# 08 — Audio (Quad Speakers)

## Symptom
- Sound card visible (`aplay -l`) but PipeWire shows Dummy sink / no sound.
- Amps may power but no audible output.

## Root causes (proven)
1. **UCM2 longname mismatch**: ALSA UCM2 matches `conf.d/sm8250/<longname>.conf` exactly. On this UEFI build the real longname was:
   `MicrosoftCorporation-TabS6-gts6l-SurfaceDuo` (not the Samsung name in repo).
2. **WirePlumber format**: S24LE selected -> silent; must pin `S16LE`.
3. **First playback after boot may fail** (`Memory_map_regions failed` / -12) — run twice.

## Confirm card longname
```bash
cat /proc/asound/cards
```

## Install UCM2 (use the real longname)
Files in `configs/alsa-ucm2/` are templates. Install to:
- `/usr/share/alsa/ucm2/Qualcomm/sm8150/HiFi.conf`
- `/usr/share/alsa/ucm2/Qualcomm/sm8150/<LONGNAME>.conf`
- symlink: `/usr/share/alsa/ucm2/conf.d/sm8250/<LONGNAME>.conf` -> `../../Qualcomm/sm8150/<LONGNAME>.conf`

Also keep a stash copy in `/usr/local/share/tabs6/ucm2/`.

Check:
```bash
alsaucm -c hw:0 list _verbs   # expect: HiFi
```

## WirePlumber S16LE pin
Install `configs/wireplumber/51-tabs6-audio.conf` to:
`/etc/wireplumber/wireplumber.conf.d/51-tabs6-audio.conf`

Restart user services:
```bash
sudo -u tabs6 XDG_RUNTIME_DIR=/run/user/1000 systemctl --user restart wireplumber pipewire pipewire-pulse
```

## Test
```bash
sudo -u tabs6 XDG_RUNTIME_DIR=/run/user/1000 wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.2
aplay -D plughw:0,0 -f S16_LE -r 48000 -c 2 /usr/share/sounds/alsa/Front_Center.wav
aplay -D plughw:0,0 -f S16_LE -r 48000 -c 2 /usr/share/sounds/alsa/Front_Center.wav
sudo -u tabs6 XDG_RUNTIME_DIR=/run/user/1000 pw-play /usr/share/sounds/alsa/Front_Center.wav
```

## Persist across package updates
Patch `tabs6-desktop-patches.py` `UCM_CARD` to the real longname and enable `tabs6-desktop-patches.service`.
