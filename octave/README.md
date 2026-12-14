# Octave (Flatpak) + Octave Forge packages

The Fedora 44 aarch64 repos here provide `octave` and `octave-optim`, but **not** `octave-signal`
(or a usable set of Forge packages). Use the Flatpak Octave instead, then install packages
inside it.

## Install
```bash
./octave/install-octave-flatpak.sh
```

Or manually:
```bash
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.octave.Octave
flatpak run --user org.octave.Octave --no-gui --eval "pkg install -forge control"
```

Then in the Octave command window, install sequentially:
```octave
pkg install -forge struct
pkg install -forge datatypes
pkg install -forge statistics
pkg install -forge optim
pkg install -forge signal
```

## Verify
```octave
pkg list
pkg load signal
pkg load optim
```

Notes:
- Forge installs need network access and build tools; they run **inside** the Flatpak.
- Order matters: `control` and `statistics`/`struct` are dependencies of `optim`/`signal`.
- For the native Fedora Octave, `octave-optim` is available via dnf (see `docs/15`).
