# Kernel Notes (6.12)

## Base
- Linux 6.12.x (6.12.0 proven)
- Config: `gts6l-mainline-linux/kernel/config/gts6lwifi_defconfig-full`
- Do not use `launch.config` for 6.12 (it targets a newer kernel).

## Required changes (proven)
- Apply all repo patches in `kernel/patches/`.
- Copy `sm8150-samsung-gts6lwifi.dts` and custom drivers (`fts1ba90a`, `sm5705_fuelgauge`) per repo instructions.
- `gcc-sm8150.c`: set affected UFS/USB branch clocks to `BRANCH_HALT_SKIP`.
- GPU (Adreno 640 headless path): apply the 4 edits documented in repo GPU.md (adreno_device/a6xx_gpu/msm_drv/simpledrm DMA mask); build via normal `make modules`.
- USB: include dwc3 role-switch userspace-control patch so `usb-role` works.

## Sanity checks
```bash
grep -n BRANCH_HALT_SKIP drivers/clk/qcom/gcc-sm8150.c | wc -l
dtc -I dtb -O dts -o /tmp/gts6.dts arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dtb
grep -n "qcom,kgsl-3d0\|dr_mode\|usb-role-switch\|sdhc_2" /tmp/gts6.dts | head
```

## SD card
Enable `sdhc_2` node using values from device DTBO/overlay; rebuild DTB and reinstall to ESP.
