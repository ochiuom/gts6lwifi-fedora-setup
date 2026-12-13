# S Pen (Wacom W9021) — working offline digitizer

The S Pen works with a small mainline driver plus a DTS overlay that powers the chip. This is
the **final, working** configuration (after orientation was debugged with `libinput`).

## What was lacking -> what fixed it
Enabling the bus was **necessary but not sufficient**: the controller came up, the chip stayed
dead. The module was **newly built**, not "re-enabled" — the stock kernel did not have it.

| What was missing | Symptom | What we added | Result |
|---|---|---|---|
| Chip power rail | `i2c-6` up but `i2cget -y 6 0x56` -> "Read failed" | `regulator-fixed` `wacom_ldo_en` on **TLMM GPIO 68** (3.3 V, active-high, boot-on) + `avdd-supply` | chip powers and ACKs |
| Pin setup | IRQ/FWE not configured | pinctrl: gpio 5 input/no-bias, gpio 11 output-low; `interrupts-extended`; `flash-enable-gpios` | interrupts + boot release |
| I2C bus | `i2c14` disabled | `&i2c14 { status = "okay"; clock-frequency = <400000>; }` | controller = `i2c-6` (`c90000.i2c`) |
| Driver | stock kernel has no `gts7fe_w9021`; nothing binds | build/install `gts7fe_w9021.ko`, Kconfig `-m`, `depmod`, reboot | binds `0x56`, registers input |
| Orientation | corners flipped/swapped | remove `x-invert`, `y-invert`, `xy-switch`; keep `units-per-mm=<100>` | top-left `0/0` mm |

"Power" and "driver" were **both** required; neither alone works. Orientation was a third,
DTS-only fix (no driver rebuild — just rebuild/reflash the DTB).

## What makes it work
1. **Power the chip.** `i2c14` being up is not enough. The pen's 3.3 V rail is a
   `regulator-fixed` on **TLMM GPIO 68** (active-high, `regulator-boot-on`), plus pinctrl for
   IRQ **gpio 5** and FWE **gpio 11** (held low). Without the supply, `i2cget -y 6 0x56`
   returns "Read failed".
2. **Driver.** Read-only `samsung,gts7fe-w9021` driver (from the S7 FE mainline port) bound at
   `0x56` on `i2c-6` (`c90000.i2c` under `geniqup@cc0000`), reporting a tablet with
   `max 22656x14160`, pressure 4095, tilt 63/63.
3. **Orientation.** Final flags: **none** — no `samsung,x-invert`, no `samsung,y-invert`, no
   `samsung,xy-switch`; only `samsung,units-per-mm = <100>;`. Raw hardware maps top-left to
   `(0,0)`, bottom-right to `(~226, ~141)` mm.

## Files
```text
spen/
  spen-i2c14.dts          # the exact working overlay fragment (append to the board DTS)
  build-spen-vm.sh        # VM: fetch/extract driver, add overlay, build dtbs+modules, snapshot
  install-spen-tablet.sh  # tablet: install .ko, flash DTB to /dev/sda27 with fallback, reboot
  GOTCHAS.md              # symptom -> cause -> fix (read this first)
```

Upstream driver patch (linked, not copied):
`https://raw.githubusercontent.com/taaglab/gts7fewifi-mainline/main/kernel/patches/0002-input-add-gts7fe-w9021.patch`

## Build (VM, `~/kernel-work/linux-6.12`)
```bash
./spen/build-spen-vm.sh
# -> drivers/input/touchscreen/gts7fe_w9021.ko
# -> arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dtb
# -> ~/S6_vm_backup_20261212/spen-working-<ts>/ (ko, dtb, dts, SHA256SUMS)
```

## Deploy (tablet)
```bash
# copy the two artifacts to /tmp on the tablet, then:
scp .../gts7fe_w9021.ko .../sm8150-samsung-gts6lwifi.dtb root@gts6lwifi:/tmp/
sudo ./spen/install-spen-tablet.sh            # installs, flashes /dev/sda27, reboots
# or: sudo ./spen/install-spen-tablet.sh /tmp/gts7fe_w9021.ko /tmp/sm8150-samsung-gts6lwifi.dtb --no-reboot
```
The script keeps the previous DTB as `sm8150-prev.dtb` and adds a `fedora-prev.conf` boot entry.

## Verify (after reboot)
```bash
dmesg | grep -iE 'w9021|wacom|digitizer|6-0056'
lsmod | grep -E 'gts7fe_w9021|i2c_dev'
i2cdetect -y 6                                  # 0x56 shows 'UU' (driver bound)
ls /proc/device-tree/soc@0/geniqup@cc0000/i2c@c90000/digitizer@56/
libinput debug-events --show-keycodes | grep -iE 'tablet|pen'
```
Touch **top-left first**, then **bottom-right**: expect ~`0 / 0` mm and ~`226 / 141` mm
(`libinput` prints millimetres, not percent).

Expected dmesg:
```text
gts7fe-w9021 6-0056: enabling AVDD (L13)
gts7fe-w9021 6-0056: W9021 fw 42ff402a bl 03: max 22656x14160, pressure 4095, tilt 63/63, height 255
input: Wacom W9021 S Pen as .../c90000.i2c/i2c-6/6-0056/input/inputN
```

## Safety
Do not touch `abl xbl tz hyp aop modem efs sec_efs persist PIT`; do not change `simpledrm`
display resolution/refresh/scale while testing the pen.

See `GOTCHAS.md` for every failure mode (unpowered chip, wrong partition path, mm-vs-percent,
orientation math, duplicate DTS blocks, GPIO chip confusion, KVER mismatch, reboot hygiene).
