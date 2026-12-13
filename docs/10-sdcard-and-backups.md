# 10 — microSD (sdhc_2) and Backups

## microSD
Symptom: no `mmcblk*` SD device. Check:
```bash
dmesg | grep -iE 'sdhci|mmc|sdhc' | tail -n 60
ls /sys/bus/platform/drivers | grep -i sdhci
lsblk
```

Fix: enable `sdhc_2` in `sm8150-samsung-gts6lwifi.dts` using values from the device DTBO/overlay (`sdhc_2` fragment). Rebuild DTB, install to ESP, reboot.

Successful probe looked like:
```text
mmc0: new UHS SDR104 SDXC card
mmcblk0: mmc0:0001 ... 59.6 GiB
mmcblk0: p1
```

Mount:
```bash
lsblk -f /dev/mmcblk0
sudo dnf install -y exfatprogs   # if exFAT
sudo mkdir -p /mnt/sd
sudo mount -t exfat /dev/mmcblk0p1 /mnt/sd
# FAT32: sudo mount -o uid=1000,gid=1000,umask=022 /dev/mmcblk0p1 /mnt/sd
```
Unmount before removal: `sudo umount /mnt/sd`.

Note: `sdc*` entries seen in logs were a UFS LUN, not the SD card.

## Backups (minimum)
- Mac: raw partition dumps + SHA256SUMS, `new-boot.img`, `vbmeta-flags3.img`, ESP image, sparse rootfs image, fw-bundle (private), `pam-systemd.tar.gz`.
- VM: kernel `.config`, `Image`, DTB, gcc-sm8150 patch/notes, repo commit hash.
- Tablet: tar of `/usr/local/share/tabs6/ucm2`, `/usr/share/alsa/ucm2/Qualcomm/sm8150`, WirePlumber conf, modules-load, desktop-patches script, `/lib/modules/$(uname -r)`.
- Off-device copy (external SD or other host).

Use `scripts/backup-tablet-configs.sh` as a template.
