# 2026-12-13 — Initial repo structure import

- Created modular repo layout for gts6lwifi Fedora setup.
- Imported proven config templates: UCM2 (real SurfaceDuo longname), WirePlumber S16LE pin, audio module-load, dnf excludes, tailscaled nftables drop-in, systemd-boot entry.
- Added step-by-step docs from successful bring-up path (UEFI/6.12/PAM/audio/USB/Tailscale/SD).
- Excluded proprietary firmware, dumps, secrets, and personal logs by .gitignore.
