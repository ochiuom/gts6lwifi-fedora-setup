# 11 — Troubleshooting (Proven)

| Symptom | Cause | Fix |
|---|---|---|
| Black screen, kwin_wayland SIGABRT, "Could not create wayland socket" | missing `pam_systemd.so` => no logind session / no `/run/user/1000` | install version-matched `systemd-pam` module, reboot |
| KWin "Failed to find working output layer configuration" | bad env `KWIN_COMPOSE=Q`, `LIBGL_ALWAYS_SOFTWARE=1`, `KWIN_DRM_NO_AMS=1` | remove from `/etc/environment` and plasma env |
| UFS `Host init failed -5` / reset / read-only | GCC UFS/USB clocks need `BRANCH_HALT_SKIP`; early I/O pressure | patch gcc-sm8150; mask heavy first-boot services; offline e2fsck/resize |
| TWRP can't mount ext4 | modern `orphan_file` feature | `tune2fs -O ^orphan_file` on image |
| `dd` to sda27 fails "busy" | cache mounted | unmount `/sdcard /data /cache` mounts first |
| USB on Mac: no serial/network | RNDIS (no macOS driver) or wrong role | use ECM+ACM; check role + UDC state |
| No sound / Dummy sink / silent amps | UCM2 longname mismatch + S24LE | install UCM2 for real longname; pin WirePlumber S16LE |
| First sound after boot fails | known first-stream issue | play twice |
| SD card not detected | `sdhc_2` DT node disabled | enable node from DTBO values, rebuild DTB |
| DNF/TLS errors | wrong clock / broken DNS | set time; fix resolv.conf/resolved |
| tailscaled fails | iptables/nftables mismatch | `TS_DEBUG_FIREWALL_MODE=nftables` drop-in |
| Lock screen password rejected | layout/caps, wallet prompt, clock skew | type in visible field; check Wallet; `passwd tabs6` over SSH |

## Useful diagnostics
```bash
uname -a; cat /proc/cmdline
loginctl; ls -ld /run/user/1000
ls /dev/dri
journalctl -b -p err --no-pager | tail -n 120
dmesg | grep -iE 'ufshc|msm|adreno|ath10k|dwc3|mmc|snd' | tail -n 120
```
