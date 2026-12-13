# 00 — Overview and Safety

## Target
- Device: Samsung Galaxy Tab S6 Wi-Fi (`SM-T860`, codename `gts6lwifi`)
- SoC: Qualcomm SM8150 (Snapdragon 855)
- OS: Fedora 44 aarch64 + KDE Plasma Wayland
- Kernel baseline: mainline Linux `6.12.0` (repo-proven)
- Boot chain: Project Aloha UEFI (in patched `boot.img`) -> `systemd-boot` on ESP (`sda27`/cache) -> Linux 6.12 -> Fedora root on `userdata` (`sda30`)

## Partition map (verify before every write)
| Name | Typical node | Role | Policy |
|---|---|---|---|
| boot | `sda20` | Aloha UEFI payload / boot image | write only the built image |
| vbmeta | `sda19` | AVB flags | write only patched vbmeta |
| cache / ESP | `sda27` | FAT32 ESP (`BOOTAA64.EFI`, Image, DTB, loader) | write ESP image |
| userdata | `sda30` | Fedora ext4 rootfs | write rootfs image / mount for fixes |
| abl,xbl,tz,hyp,aop | - | bootloaders/trustzone | **NEVER WRITE** |
| modem,efs,sec_efs,persist | - | modem/calibration | **NEVER WRITE** (backup read-only) |

Confirm: `ls -la /dev/block/by-name/`

## Non-negotiable rules
1. Back up critical partitions read-only before flashing.
2. Never flash bootloader/trustzone/modem/efs/persist/pit.
3. On `simpledrm`, do **not** change resolution/refresh/scale (hard-crash risk).
4. Keep `efi=noruntime` and known-good cmdline unless you have a reason.
5. Exclude `kernel*,linux-firmware*,systemd-boot*,grub2*,shim*` from dnf upgrades.
6. Do not commit firmware blobs, MAC addresses, serials, tokens, or private logs.

## What "done" looks like
- `loginctl` shows a `tabs6` user session and `/run/user/1000` exists.
- KDE Plasma desktop is usable on Wayland.
- Wi-Fi/BT/audio/USB/SSH/Tailscale/SD behave as documented.
- Backups and checksums exist off-device.
