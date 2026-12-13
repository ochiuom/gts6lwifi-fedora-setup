# Backup Inventory (example)

| Item | Location | SHA256 | Notes |
|---|---|---|---|
| boot.img (stock) | raw-partitions/ | ... | read-only dump |
| vbmeta.img (stock) | raw-partitions/ | ... | read-only dump |
| new-boot.img | images/ | ... | Aloha UEFI |
| vbmeta-flags3.img | images/ | ... | AVB flags=3 |
| cache-esp-48m.img | images/ | ... | ESP |
| fedora44-kde-sparse.img | images/ | ... | rootfs |
| pam-systemd.tar.gz | images/ | ... | matches systemd version |
| kernel Image | kernel/ | ... | 6.12 |
| gts6lwifi.dtb | kernel/ | ... | |

Store copies off-device. Do not store EFS/modem/calibration in public repos.
