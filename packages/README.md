# Packages (CLI + GUI) for the Fedora-on-tablet desktop

Two curated dnf package lists + installers, split so you can run the lean CLI set first and the
heavier GUI set only when you want a full desktop.

## Files
```text
packages/
  cli/packages.txt   core CLI/TUI tooling (bulk install, --skip-unavailable)
  cli/install.sh
  gui/packages.txt   desktop/app packages (one-by-one, tolerates missing)
  gui/install.sh
```

## Install
```bash
./packages/cli/install.sh     # curl/git/ripgrep/bat/eza/yazi/ffmpeg/pandoc/...
./packages/gui/install.sh     # gimp/inkscape/octave/octave-optim/zathura/qbittorrent/telegram/...
```

## What's included (highlights)
- **CLI:** core utils, modern TUI (`btop`, `glances`, `yazi`, `eza`, `bat`, `fd-find`, `ripgrep`),
  sysinfo (`lshw`, `nvme-cli`, `smartmontools`), net (`ethtool`, `iperf3`, `bandwhich`),
  media/doc (`ffmpeg`, `poppler-utils`, `pandoc`, `qpdf`, `gnuplot`), Android (`android-tools`, `scrcpy`).
- **GUI:** browsers/chat (`telegram-desktop`), editors (`gimp`, `inkscape`), science (`octave`, `octave-optim`),
  docs (`zathura`, `evince`, `pdfsam`), media (`audacious`, `smplayer`, `audacity`), files
  (`nemo`, `gvfs*`), torrents (`qbittorrent`), `tigervnc-server`.

## Removed (per device testing)
- **zoom**, **spotify**, **spotify-client**, **lpf-spotify-client**, **ghostty** — not available /
  not installable on this Fedora aarch64 device, so they were dropped from the list.

## Notes
- CLI uses bulk `dnf install --skip-unavailable` (fast, one transaction).
- GUI installs **one package at a time** so an unavailable package doesn't abort the rest; it also
  prints an Installed/Skipped summary and re-applies the Tab S6 udev hide rule if present.
- RPM Fusion is assumed for some desktop bits; enable it first if a package 404s.
- These are *optional* niceties; none are required to boot or to run the AI/TeX/Python stacks.
