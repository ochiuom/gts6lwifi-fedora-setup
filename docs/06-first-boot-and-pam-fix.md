# 06 — First Boot and the PAM/logind Fix (Black Screen)

## Symptom
- Kernel boots, simpledrm comes up, autologin starts.
- Screen stays black.
- Journal shows: `kwin_wayland_wrapper` terminated SIGABRT; session log: `Could not create wayland socket`.
- No real user session / no `/run/user/1000`.

## Not the cause
- Not a missing initramfs (ESP entry had no initrd; modules came from userdata).
- Not primarily GPU. simpledrm+llvmpipe can run KWin.
- Stale KWin env vars can also break KWin (`KWIN_COMPOSE=Q`, `LIBGL_ALWAYS_SOFTWARE=1`, `KWIN_DRM_NO_AMS=1`) — remove if present.

## Actual cause
`pam_systemd.so` missing from the rootfs (systemd-pam package content absent). PAM opens session but logind never creates `/run/user/1000` / user manager session.

## Fix (version must match installed systemd)
On Fedora VM:
```bash
mkdir -p ~/pamfix && cd ~/pamfix
rpm -q systemd           # confirm target version on tablet image, e.g. 259.10-1.fc44
dnf download --releasever=44 --forcearch=aarch64 systemd-pam-<VERSION>.fc44
rpm2cpio systemd-pam-*.rpm | cpio -idmv './usr/lib64/security/*'
file usr/lib64/security/pam_systemd.so
readelf -d usr/lib64/security/pam_systemd.so | grep NEEDED
# NEEDED must reference libsystemd-shared-<SAME-VERSION>.so
tar --owner=0 --group=0 -czf pam-systemd.tar.gz usr
```

Install from TWRP:
```bash
adb push pam-systemd.tar.gz /tmp/
adb shell 'mkdir -p /mnt/fedora && mount -t ext4 /dev/block/by-name/userdata /mnt/fedora && \
  tar -xzf /tmp/pam-systemd.tar.gz -C /mnt/fedora && \
  chown root:root /mnt/fedora/usr/lib64/security/pam_systemd*.so && \
  chmod 755 /mnt/fedora/usr/lib64/security/pam_systemd*.so && \
  ls -l /mnt/fedora/usr/lib64/security/pam_systemd*.so && sync && umount /mnt/fedora'
```

Verify PAM stack has `pam_systemd.so` (authselect system-auth). Then reboot.

## Success
- `loginctl` lists a session for `tabs6`
- `/run/user/1000` exists
- KDE Plasma appears
