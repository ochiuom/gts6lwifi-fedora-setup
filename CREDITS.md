# Credits / Upstream

This repo is **not** the original mainline port. It is a personal Fedora bring-up companion (configs + notes + scripts) created after troubleshooting a real device.

## Upstream / reference
- **Bentlybro/gts6l-mainline-linux** — mainline Linux port, kernel config/patches/DTS/drivers, bootloader/userspace/docs that this setup is based on.
  - https://github.com/Bentlybro/gts6l-mainline-linux
- **Project Aloha (sm8150 UEFI)** — UEFI boot path used by the port (as referenced by the upstream project).
- **taaglab/gts7fewifi-mainline** — Wacom W9021 (`gts7fe_w9021`) read-only S Pen driver patch
  (`kernel/patches/0002-input-add-gts7fe-w9021.patch`) used for the digitizer; linked, not copied.
  - https://github.com/taaglab/gts7fewifi-mainline
- Linux mainline, Fedora, systemd, KDE/Plasma, PipeWire/WirePlumber, ALSA/UCM, ModemManager/qrtr/tqftpserv/rmtfs/ath10k projects.

## What this repo adds (my troubleshooting/validation)
- Fedora 44 rootfs bring-up on `gts6lwifi` (not a generic copy of upstream docs).
- Documented failures and validated fixes:
  - black screen: `kwin_wayland` SIGABRT caused by missing `pam_systemd.so` (version-matched to installed systemd) -> no logind session / no `/run/user/1000`.
  - UFS instability symptoms and the proven mitigations used (BRANCH_HALT_SKIP, e2fsck/resize/offline checks, service masking during bring-up).
  - ext4 `orphan_file` (FEATURE_C12) breaking TWRP mount/resize -> `tune2fs -O ^orphan_file`.
  - audio silent despite card present: real UCM longname was `MicrosoftCorporation-TabS6-gts6l-SurfaceDuo` (UEFI identity) + WirePlumber needed `S16LE` pin.
  - macOS USB networking needed ECM+ACM (RNDIS recipe not usable on macOS).
  - tailscaled on custom kernel needed `TS_DEBUG_FIREWALL_MODE=nftables`.
  - microSD required enabling `sdhc_2` DT node; mount verified.
  - S Pen (Wacom W9021): bus alone was not enough — the chip is unpowered without a
    `regulator-fixed` on TLMM GPIO 68; final coordinate mapping needs **no** invert/swap flags
    (`samsung,units-per-mm = <100>`), which was found by measuring corners in `libinput` (mm, not %).
- Modular scripts/config templates for the fixes above.

## Development assistance
- AI.

## Policy
- No proprietary firmware blobs, no EFS/modem/persist dumps, no personal secrets.
- Upstream patches/code are linked/referenced, not copied and relicensed here.
