# 15 — Desktop packages (CLI + GUI)

Two curated dnf lists for a usable Fedora-on-tablet experience. Optional; independent of the
AI / TeX Live / Python stacks.

## 15.1 CLI/TUI set
```bash
./packages/cli/install.sh
```
Source: `packages/cli/packages.txt` — bulk `dnf install --skip-unavailable`.
Covers core utils, modern CLI/TUI (yazi, eza, bat, fd, rg, btop, glances), hardware/disk
(lshw, nvme-cli, smartmontools, usbutils), networking (ethtool, iperf3, bandwhich, tor),
media/doc conversion (ffmpeg, poppler-utils, pandoc, qpdf, gnuplot), Android (android-tools, scrcpy).

## 15.2 GUI set
```bash
./packages/gui/install.sh
```
Source: `packages/gui/packages.txt` — installed one-per-line so misses don't abort.
Includes telegram-desktop, gimp, inkscape, octave + octave-optim, zathura/evince/pdfsam,
audacious/smplayer/audacity, nemo + gvfs (mtp/smb), quibbittorrent, tigervnc-server,
nextcloud-client, joplin, shotwell.

`octave-optim` is the Fedora RPM for Octave Forge `optim` (Fedora 44 aarch64 ships 1.6.2).
In Octave: `pkg load optim`; verify with `pkg list optim`. For upstream 1.6.3 use
`pkg install -forge optim` (needs build deps + network).

## 15.3 Removed packages
- `zoom`, `spotify`, `spotify-client`, `lpf-spotify-client`, `ghostty` were removed: not available /
  not installable on this Fedora aarch64 device.

## 15.4 Notes / troubleshooting
- Enable **RPM Fusion** first if a desktop package 404s:
  `sudo dnf install https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm`
- The GUI script re-applies `/etc/udev/rules.d/99-hide-android-partitions.rules` (if present) so
  Android partitions stay hidden from udisks/file managers on the tablet.
- Skim the summary output for `Skipped/Unavailable`; use `dnf search <name>` to find replacements.
- `--skip-unavailable` (CLI) silently drops unknown names — check for surprises after a release upgrade.
