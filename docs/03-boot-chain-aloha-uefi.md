# 03 — Boot Chain (Project Aloha UEFI)

## Goal
Boot: Samsung ABL -> Project Aloha UEFI (in `boot`, sda20) -> systemd-boot (ESP, sda27) -> Linux 6.12.

## Inputs
- Stock `boot.img` (sda20 dump), stock `vbmeta.img`
- Project Aloha `SM8150_EFI_NOSB.fd`
- DualBootKernelPatcher + `DualBoot.Sm8150.cfg` + `ShellCode.Cepheus.bin`
- `gts6l-mainline-linux/bootloader/build-boot-image.sh`

## Build boot image
```bash
cd ~/boot-work
PATH="$HOME/boot-work:$PATH" \
PATCHER="$HOME/boot-work/DualBootKernelPatcher/build/DualBootKernelPatcher" \
CFG="$HOME/boot-work/DualBootKernelPatcher/Config/DualBoot.Sm8150.cfg" \
bash ~/gts6l-mainline-linux/bootloader/build-boot-image.sh \
  "$HOME/boot-work/stock-boot.img" \
  "$HOME/boot-work/SM8150_EFI_NOSB.fd" \
  "$HOME/boot-work/DualBootKernelPatcher/build/ShellCode/ShellCode.Cepheus.bin" \
  "$HOME/boot-work/new-boot.img"
```

## Patch vbmeta (flags=3)
```bash
python3 - <<'PY'
b=bytearray(open('stock-vbmeta.img','rb').read()); assert b[:4]==b'AVB0'
b[0x78:0x7c]=b'\x00\x00\x00\x03'; open('vbmeta-flags3.img','wb').write(b); print('ok')
PY
```

## Flash (Download Mode)
```bash
heimdall detect
heimdall flash --BOOT ~/tab-s6-linux-files/new-boot.img \
               --VBMETA ~/tab-s6-linux-files/vbmeta-flags3.img --verbose
```

## Success
Windows/Aloha logo appears (or UEFI shell if ESP not prepared). Do not touch `abl/xbl/tz`.
