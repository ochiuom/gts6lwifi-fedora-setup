# 01 — Host Prep (macOS + Fedora VM)

## macOS host
```bash
brew install --cask android-platform-tools
brew install heimdall
adb version
heimdall version
```

Working dir (keep everything here, not /tmp):
```bash
mkdir -p "$HOME/tab-s6-linux-files"/{raw-partitions,fw-bundle,worklogs,images}
```

## Fedora aarch64 VM (UTM, recommended for build)
```bash
sudo dnf update -y
sudo dnf install -y git bc bison flex elfutils-libelf-devel openssl-devel \
  gcc gcc-aarch64-linux-gnu make dtc python3 cpio rpm-build \
  android-tools e2fsprogs dosfstools rsync tar xz unzip \
  systemd-boot-unsigned qemu-user-static
```

Mount shared folder (example; adjust mount tag):
```bash
sudo mkdir -p /mnt/mac
# sudo mount -t 9p -o trans=virtio,version=9p2000.L,access=any share /mnt/mac
```

## Verify
- `adb devices` sees tablet (TWRP/adb).
- `heimdall detect` sees tablet in Download Mode only.
- VM can read/write shared folder.
