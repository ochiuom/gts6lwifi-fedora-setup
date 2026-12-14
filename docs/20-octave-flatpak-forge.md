# 20 — Octave via Flatpak (+ Forge packages)

On this aarch64 Fedora 44 device, native `octave` and `octave-optim` are available from dnf, but
`octave-signal` is not. Use the Flatpak build and add Forge packages inside it.

## 20.1 Install
```bash
./octave/install-octave-flatpak.sh
```

That script runs:
```bash
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.octave.Octave
flatpak run --user org.octave.Octave --no-gui --eval "pkg install -forge control"
```

## 20.2 Forge packages (in Octave, sequentially)
```octave
pkg install -forge struct
pkg install -forge datatypes
pkg install -forge statistics
pkg install -forge optim
pkg install -forge signal
```

## 20.3 Verify
```octave
pkg list
pkg load signal
pkg load optim
```

See `octave/README.md` for notes. Native-dnf alternative: `sudo dnf install -y octave-optim`
(covered in `docs/15`).
