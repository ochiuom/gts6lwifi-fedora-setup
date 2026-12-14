## Screenshots

| KDE Desktop Overview | System & Hardware Info (`fastfetch`) |
| :---: | :---: |
| ![KDE Desktop Overview](Screenshots/kde-desktop-overview.jpg) | ![Fastfetch](Screenshots/fastfetch.png) |

| Local AI (`llama.cpp`) | Scientific Computing (Octave & ROOT) |
| :---: | :---: |
| ![Local AI Llama](Screenshots/local-AI_llama.png) | ![Octave and ROOT Fitting](Screenshots/octave-root-fitting.png) |

> Additional screenshots and hardware photos are available in the [`Screenshots/`](Screenshots/) directory.


# gts6lwifi-fedora-setup

Reproducible, modular setup notes and configs for running **Fedora Linux (aarch64) on Samsung Galaxy Tab S6 Wi-Fi (`gts6lwifi`, SM-T860, SM8150)** with mainline Linux.

This repo is **documentation + config + scripts**. It does **NOT** ship proprietary firmware, device-unique dumps, or secrets.

**New here?** Read [`CHRONOLOGY.md`](CHRONOLOGY.md) for the end-to-end order (sector backup -> Fedora -> fixes -> S Pen).

## Status (verified working items)
- Project Aloha UEFI -> systemd-boot -> Linux 6.12 (`gts6lwifi` DTB) -> Fedora 44 root on `userdata` (`sda30`)
- KDE Plasma Wayland on `simpledrm`
- Black-screen fix: missing `pam_systemd.so` (version-matched to installed `systemd`) restored
- Wi-Fi (WCN3990/ath10k) + Bluetooth (with device BT addr) via firmware/services
- Audio: UCM2 profile under real card longname `MicrosoftCorporation-TabS6-gts6l-SurfaceDuo` + WirePlumber `S16LE` pin
- USB gadget (ECM+ACM for macOS), SSH, Tailscale (nftables mode)
- microSD (`sdhc_2`) after DT enable (mount/verify)
- Offline dictionary: `dictd` + WordNet 3.0 (`dict` works without `-h localhost`)
- S Pen (Wacom W9021): read-only driver + GPIO-68 power regulator; orientation = no invert/swap

## Safety (read first)
- **Never write/erase:** `abl,xbl,tz,hyp,aop,modem,efs,sec_efs,persist,pit`.
- Back up partitions read-only before touching boot/vbmeta/cache/userdata.
- Do **not** change display resolution/refresh/scale on `simpledrm` (can hard-crash SoC).
- Exclude kernel/firmware/bootloader from `dnf upgrade`.

## Repo layout
```text
docs/                 step-by-step guides (modular)
configs/              etc/ and boot config templates (safe to publish)
scripts/              idempotent apply/verify helpers
kernel/notes/         kernel build/patch notes (no vendor blobs)
firmware/             README + manifest ONLY (no blobs)
backups/              backup inventory templates
ai/                   local AI stack (llama.cpp + qwen-agent + systemd unit)
texlive/              physics/quantum/beamer TeX Live set (dnf package list + scripts)
python/               Miniforge + Sage + ROOT conda env (scripts + package spec)
packages/             CLI + GUI dnf package lists and installers (+ local-bin tools)
dictionary/           offline dictd + WordNet 3.0 dictionary (+ hunspell/aspell helpers)
spen/                 Wacom W9021 S Pen: driver build + working DTS overlay + deploy/gotchas
shell/                consolidated zsh+CLI installer (setup-zsh-cli.sh) + real config + traps
octave/               Flatpak Octave + Forge package install (signal/optim/...)
nvim/                 Neovim + NvChad starter installer (Mason/Tree-sitter)
Screenshots/          reviewed device/desktop captures (see Screenshots/README.md)
```

## Quick start (on the tablet, after Fedora boots)
```bash
# review then apply safe local configs (audio/ucm/wireplumber/modules/dnf)
sudo ./scripts/apply-audio.sh
sudo ./scripts/apply-dnf-excludes.sh
./scripts/verify.sh
```

## Documentation map
1. [`docs/00-overview-and-safety.md`](docs/00-overview-and-safety.md)
2. [`docs/01-host-prep-macos-vm.md`](docs/01-host-prep-macos-vm.md)
3. [`docs/02-backup-and-firmware-extraction.md`](docs/02-backup-and-firmware-extraction.md)
4. [`docs/03-boot-chain-aloha-uefi.md`](docs/03-boot-chain-aloha-uefi.md)
5. [`docs/04-kernel-build-6.12.md`](docs/04-kernel-build-6.12.md)
6. [`docs/05-esp-and-rootfs.md`](docs/05-esp-and-rootfs.md)
7. [`docs/06-first-boot-and-pam-fix.md`](docs/06-first-boot-and-pam-fix.md)
8. [`docs/07-wifi-bluetooth.md`](docs/07-wifi-bluetooth.md)
9. [`docs/08-audio.md`](docs/08-audio.md)
10. [`docs/09-usb-ssh-tailscale.md`](docs/09-usb-ssh-tailscale.md)
11. [`docs/10-sdcard-and-backups.md`](docs/10-sdcard-and-backups.md)
12. [`docs/11-troubleshooting.md`](docs/11-troubleshooting.md)
13. [`docs/12-local-ai-llama-qwen.md`](docs/12-local-ai-llama-qwen.md)
14. [`docs/13-texlive-physics-beamer.md`](docs/13-texlive-physics-beamer.md)
15. [`docs/14-python-sage-env.md`](docs/14-python-sage-env.md)
16. [`docs/15-packages-cli-gui.md`](docs/15-packages-cli-gui.md)
17. [`docs/16-shell-zsh.md`](docs/16-shell-zsh.md)
18. [`docs/17-local-bin-tools.md`](docs/17-local-bin-tools.md)
19. [`docs/18-dictionary-wordnet.md`](docs/18-dictionary-wordnet.md)
20. [`docs/19-s-pen-wacom-w9021.md`](docs/19-s-pen-wacom-w9021.md)
21. [`docs/20-octave-flatpak-forge.md`](docs/20-octave-flatpak-forge.md)
22. [`docs/21-nvim-nvchad.md`](docs/21-nvim-nvchad.md)

## Provenance / honesty
This is based on the upstream **Bentlybro/gts6l-mainline-linux** port (and Project Aloha). I did **not** author the original port.

I wrote this repo after actually troubleshooting the device when upstream steps were not enough/clear for my Fedora setup. The value here is the validated Fedora-specific fixes and notes (PAM/logind black-screen fix, audio longname+S16LE, macOS ECM USB, Tailscale nftables, SD card DT note, recovery/backup workflow). See [`CREDITS.md`](CREDITS.md).

Personal identifiers, MACs, serials, tokens, and firmware blobs are intentionally excluded.



## License
- Scripts, configs, and tooling (`scripts/`, `packages/`, `shell/`, `python/`, `texlive/`, `ai/`, `dictionary/`, `spen/`, `octave/`, `nvim/`): **MIT** — see `LICENSE-scripts-MIT.txt`.
- Documentation (`docs/`, `README.md`, `CHRONOLOGY.md`): **CC BY-SA 4.0** — https://creativecommons.org/licenses/by-sa/4.0/
- No license is granted for proprietary firmware or vendor blobs.
