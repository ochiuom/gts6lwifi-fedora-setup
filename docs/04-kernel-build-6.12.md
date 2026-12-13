# 04 — Kernel Build (Mainline 6.12)

## Use the right base
- Kernel: `linux-6.12.x` (6.12.0 proven)
- Config: `kernel/config/gts6lwifi_defconfig-full` (**use this**)
- Do **not** use `launch.config` as 6.12 base (7.2.0 header).

## Build
```bash
cd ~/kernel-work
tar xf linux-6.12.tar.xz && cd linux-6.12
cp ~/gts6l-mainline-linux/kernel/config/gts6lwifi_defconfig-full .config
cp ~/gts6l-mainline-linux/kernel/dts/sm8150-samsung-gts6lwifi.dts arch/arm64/boot/dts/qcom/
cp ~/gts6l-mainline-linux/kernel/drivers/fts1ba90a.c drivers/input/touchscreen/
cp ~/gts6l-mainline-linux/kernel/drivers/sm5705_fuelgauge.c drivers/power/supply/
# add Kconfig/Makefile entries per repo driver notes

for p in ~/gts6l-mainline-linux/kernel/patches/*.patch; do patch -p1 < "$p"; done
make olddefconfig
make -j$(nproc) Image dtbs modules
```

## Mandatory fixes (successful run)
### UFS/USB clocks
SM8150/Aloha TZ reports unreliable branch-halt status. Set affected GCC clocks to `BRANCH_HALT_SKIP` in `drivers/clk/qcom/gcc-sm8150.c` (UFS/USB-related clocks per repo notes).
```bash
grep -n "BRANCH_HALT_SKIP" drivers/clk/qcom/gcc-sm8150.c | wc -l
```

### GPU (msm / Adreno 640) — apply per GPU.md
- `adreno_device.c`: treat `qcom,kgsl-3d0` as headless master trigger.
- `a6xx_gpu.c`: on speedbin `-ENOENT` set `speedbin = 0`.
- `msm_drv.c`: `msm_use_mmu()` per documented path.
- `simpledrm`: 64-bit DMA mask fix.
Build `msm` via normal `make modules` (not lone module target).

## Verify DTB before shipping
```bash
dtc -I dtb -O dts -o /tmp/gts6.dts arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dtb
grep -n "qcom,kgsl-3d0\|dr_mode\|usb-role-switch\|sdhc_2" /tmp/gts6.dts | head
```

## Install modules into mounted rootfs
```bash
sudo make -C . ARCH=arm64 INSTALL_MOD_PATH="$MNT" modules_install
```
