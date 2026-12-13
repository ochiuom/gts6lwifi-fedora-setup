# 19 — S Pen: Wacom W9021 (working offline digitizer)

The S Pen (Wacom W9021 at I2C `0x56`) works with a small read-only mainline driver plus a DTS
overlay that powers the controller. Canonical artifacts: `spen/`. Read `spen/GOTCHAS.md` first.

## What was lacking -> what fixed it
Enabling the bus was **necessary but not sufficient**; the controller came up but the chip was
dead. The driver was **newly built**, not "re-enabled" (the stock kernel lacked it).

| What was missing | Symptom | What we added | Result |
|---|---|---|---|
| Chip 3.3 V rail | `i2c-6` up, `i2cget -y 6 0x56` -> "Read failed" | `regulator-fixed` on **TLMM GPIO 68** (+`avdd-supply`) | chip powers, ACKs |
| Pin mux | no IRQ/FWE config | pinctrl gpio 5 input, gpio 11 output-low | IRQ + boot release |
| I2C bus | `i2c14` off | `&i2c14 { status="okay"; clock-frequency=<400000>; }` | `i2c-6` (`c90000.i2c`) |
| Driver | nothing to bind at `0x56` | build/install `gts7fe_w9021.ko`, `depmod` | input tablet registered |
| Orientation | corners flipped/swapped | drop `x-invert`/`y-invert`/`xy-switch` | top-left `0/0` mm |

Both power and driver are required; orientation is DTS-only.

## 19.1 Why enabling `i2c14` alone "does nothing"
Turning on `i2c14` brings up only the GENI-I2C controller (it appears as **`i2c-6`**,
`c90000.i2c`). No ACK from `i2cget -y 6 0x56` means the pen has **no power**. Samsung's stock
overlay (`dtbo`, `wacom@56`) shows the rail is a `regulator-fixed` switched by **TLMM GPIO 68**
(`0x44`, active-high, `regulator-boot-on`), with **IRQ gpio 5**, **PDCT gpio 53** (`0x35`) and
**FWE gpio 11** (`0x0b`). The overlay we add supplies `wacom_ldo_en` + pinctrl; the read-only
driver only needs supply, IRQ and FWE.

## 19.2 The working overlay
Append `spen/spen-i2c14.dts` to
`arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dts` (one block, no invert/swap):
```dts
/ { wacom_ldo_en: wacom-ldo-en { compatible = "regulator-fixed";
      regulator-name = "wacom_3.3v"; regulator-min/max-microvolt = <3300000>;
      gpio = <&tlmm 68 GPIO_ACTIVE_HIGH>; enable-active-high; regulator-boot-on; }; };
&tlmm { epen_default_state: epen-default-state { int-pins { pins="gpio5"; ... input-enable; bias-disable; };
        fwe-pins { pins="gpio11"; ... output-low; }; }; };
&i2c14 { status = "okay"; clock-frequency = <400000>;
  digitizer@56 { compatible = "samsung,gts7fe-w9021"; reg = <0x56>;
    interrupts-extended = <&tlmm 5 IRQ_TYPE_LEVEL_LOW>;
    avdd-supply = <&wacom_ldo_en>; flash-enable-gpios = <&tlmm 11 GPIO_ACTIVE_HIGH>;
    pinctrl-0 = <&epen_default_state>; samsung,units-per-mm = <100>; }; };
```
Chip facts from the overlay: `max_coords 0x5880x0x3750` = **22656x14160**, pressure `0xfff`=4095,
tilt `0x3f`=63, height `0xff`=255, `ic_type 0x233d`=9021, `fw_path epen/w9021_gts5l.fw`.

## 19.3 Driver
Read-only driver from the S7 FE port (linked upstream, not copied):
`taaglab/gts7fewifi-mainline` `kernel/patches/0002-input-add-gts7fe-w9021.patch`.
`build-spen-vm.sh` extracts `drivers/input/touchscreen/gts7fe_w9021.c`, adds a
`TOUCHSCREEN_GTS7FE_W9021` Kconfig/Makefile entry, `scripts/config -m`, then builds. Expected
`dmesg`:
```text
gts7fe-w9021 6-0056: enabling AVDD (L13)
gts7fe-w9021 6-0056: W9021 fw 42ff402a bl 03: max 22656x14160, pressure 4095, tilt 63/63, height 255
input: Wacom W9021 S Pen as .../c90000.i2c/i2c-6/6-0056/input/inputN
```

## 19.4 Orientation (the confusing part)
Driver logic (`gts7fe_w9021.c`, ~119-130):
```c
if (w->x_invert) { x = w->max_x - x; tx = -tx; }
if (w->y_invert) { y = w->max_y - y; ty = -ty; }
if (w->xy_switch) { swap(x, y); swap(tx, ty); }
```
- Final working config: **no invert, no swap**, only `samsung,units-per-mm = <100>;`.
- `libinput` prints **millimetres**, not percent. `100/14` = 100 mm (of 142) / 14 mm (of 227).
- A Y value of 208 mm on a 142 mm-tall landscape area is impossible -> `xy-switch` was still on.
- Keeping both inverts made top-left read the max corner (`~226/141`) -> 180° flip.
- Verify: top-left ~`0/0` mm, bottom-right ~`226/141` mm.

## 19.5 Deploy + verify
```bash
# VM
./spen/build-spen-vm.sh
# tablet (after copying ko+dtb to /tmp)
sudo ./spen/install-spen-tablet.sh
dmesg | grep -iE 'w9021|wacom|digitizer|6-0056'
i2cdetect -y 6                  # 0x56 -> 'UU' once bound
ls /proc/device-tree/soc@0/geniqup@cc0000/i2c@c90000/digitizer@56/
libinput debug-events --show-keycodes | grep -iE 'tablet|pen'
```
The install script backs up the current DTB to `sm8150-prev.dtb`, writes a
`loader/entries/fedora-prev.conf` fallback, and uses **`/dev/sda27`** (not `/dev/block/sda27`).

## 19.6 How it goes wrong (full list in `spen/GOTCHAS.md`)
- Bus up, chip silent: missing GPIO-68 supply -> add `wacom_ldo_en`.
- `/dev/block/sda27` -> "No such file"; use `/dev/sda27`.
- "NO c90000" false negative: live path is `soc@0/geniqup@cc0000/i2c@c90000`; no `i2c14` alias.
- `libinput` mm vs percent; impossible Y => portrait swap.
- Duplicate `&i2c14` blocks (bare enable + full block) => duplicate-property build error.
- Wrong GPIO chip in manual test: TLMM is `gpiochip2` (`3100000.pinctrl`).
- KVER/vermagic mismatch; must `depmod -a`; build from a configured tree.
- Unmount + `losetup -d` before reboot; keep the fallback DTB entry.
