# 05 — ESP and Fedora Rootfs

## 5.1 ESP image (cache / sda27)
```bash
WORK=~/kernel-work
ESP="$WORK/cache-esp-48m.img"
truncate -s 48M "$ESP"; mkfs.vfat -F32 -n ESP "$ESP"
mkdir -p "$WORK/esp-mnt"; sudo mount -o loop "$ESP" "$WORK/esp-mnt"
sudo mkdir -p "$WORK/esp-mnt/EFI/BOOT" "$WORK/esp-mnt/loader/entries"
sudo cp /usr/lib/systemd/boot/efi/systemd-bootaa64.efi "$WORK/esp-mnt/EFI/BOOT/BOOTAA64.EFI"
sudo cp "$WORK/linux-6.12/arch/arm64/boot/Image" "$WORK/esp-mnt/Image"
sudo cp "$WORK/linux-6.12/arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dtb" "$WORK/esp-mnt/"
sudo cp ~/gts6lwifi-fedora-setup/configs/boot/loader/loader.conf "$WORK/esp-mnt/loader/loader.conf"
sudo cp ~/gts6lwifi-fedora-setup/configs/boot/loader/entries/fedora.conf "$WORK/esp-mnt/loader/entries/fedora.conf"
sync; sudo umount "$WORK/esp-mnt"
```

Flash (TWRP/adb preferred):
```bash
adb push cache-esp-48m.img /tmp/cache-esp.img
adb shell "dd if=/tmp/cache-esp.img of=/dev/block/sda27 bs=4M && sync && blkid /dev/block/sda27"
```

## 5.2 Fedora KDE rootfs
- Build ext4 image, dnf `--installroot` Fedora 44 aarch64 + KDE packages.
- `make modules_install` for built kernel.
- Copy firmware to `/lib/firmware/...` (no compressed xz where unsupported).
- Set hostname/fstab/user/autologin/services.
- **Before flashing:** `tune2fs -O ^orphan_file <image>` (TWRP e2fsprogs compat).
- Sparsify: `img2simg fedora44-kde-rootfs.img fedora44-kde-sparse.img`.

Flash:
```bash
adb push fedora44-kde-sparse.img /tmp/rootfs.simg
adb shell "simg2img /tmp/rootfs.simg /dev/block/sda30 && sync && e2fsck -fy /dev/block/sda30 && resize2fs /dev/block/sda30"
```

## 5.3 First-boot notes
- Add a resize-once service (`tabs6-resize-rootfs.service`) so userdata expands to full size.
- If boot reaches systemd-boot but not desktop, see PAM fix doc.
