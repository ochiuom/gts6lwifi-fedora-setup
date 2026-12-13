# S Pen — how it can go wrong (and what actually happened)

Real symptom -> cause -> fix, from the bring-up. Read this before re-running the scripts.

## 1. `i2c14` enabled, but `i2cget -y 6 0x56` -> "Error: Read failed"
Enabling the bus only brings up the controller (it appeared as **i2c-6**, `Geni-I2C`,
`c90000.i2c`). No ACK meant the **Wacom chip had no power**.
- Cause: the pen's 3.3 V rail is a `regulator-fixed` switched by **TLMM GPIO 68** (overlay
  `wacom_ldo_en`, `0x44`, active-high, `regulator-boot-on`) and it was missing from the DTS.
- Fix: add the `wacom_ldo_en` regulator + `avdd-supply` and the pinctrl (IRQ gpio 5,
  FWE gpio 11 low). See `spen-i2c14.dts`.
- Manual proof: `gpioset -z -c gpiochip2 68=1; sleep 1; i2cget -y 6 0x56` (see #6).

## 2. Wrong partition path: `/dev/block/sda27` fails
```
losetup: /dev/block/sda27: failed to set up loop device: No such file or directory
```
- Cause: on this install the ESP is exposed as **`/dev/sda27`**, not `/dev/block/sda27`.
- Fix: `losetup -f --show /dev/sda27`. (The scripts here use `/dev/sda27`.)

## 3. False "NO c90000 IN LIVE DT"
```bash
ls -d /proc/device-tree/soc/*c90000*   # -> nothing
```
- Cause: the live path is **nested**: `soc@0/geniqup@cc0000/i2c@c90000`, not `soc/*c90000*`.
- Fix: `ls /proc/device-tree/soc@0/geniqup@cc0000/i2c@c90000/`
  (`digitizer@56/` appears once the overlay + driver are live).
- Also: there is **no `i2c14` alias** in `aliases` (only `serial0`/`serial1`), so don't expect
  `/sys/firmware/devicetree/base/aliases/i2c14`. Use `i2cdetect -l` / `i2c-6`.

## 4. `libinput` numbers are millimetres, NOT percent
`100.48 / 14.08` means **100 mm along a 142 mm axis** (right of centre) and **14 mm down a
227 mm axis** (near the top) — not "100% / 14%".
- Diagnostic: a Y value of **208 mm on a 142 mm-tall landscape area is impossible** -> the
  portrait swap (`samsung,xy-switch`) was still active. That is how the bad DTB was caught.
- Final correct reading: top-left ~`0 / 0` mm, bottom-right ~`226 / 141` mm.

## 5. Orientation flags: what the driver actually does
From `gts7fe_w9021.c` (~lines 119-130):
```c
if (w->x_invert) { x = w->max_x - x; tx = -tx; }
if (w->y_invert) { y = w->max_y - y; ty = -ty; }
if (w->xy_switch) { swap(x, y); swap(tx, ty); }
```
- **Final working state: NO `samsung,x-invert`, NO `samsung,y-invert`, NO `samsung,xy-switch`.**
  Only `samsung,units-per-mm = <100>;`. Raw hardware then maps top-left -> `(0,0)`.
- Intermediate wrong states we hit:
  - `y-invert` + `xy-switch` -> portrait swap active (Y beyond panel size).
  - adding `x-invert` -> still wrong.
  - keeping **both** inverts, swap off -> top-left read the **max** corner (`~226/141`): a
    180° flip. Confirmed that `x_invert`/`y_invert` subtract from max.
- Tip: change one flag set at a time and re-measure corners; don't guess.

## 6. GPIO chip confusion (manual power test)
`gpiodetect` shows several chips. The **TLMM** is **`gpiochip2` = `3100000.pinctrl` (176 lines)**,
not `f100000` (an `awk '/f100000/'` picks the wrong chip).
```bash
gpioset -z -c gpiochip2 68=1     # power the pen rail for a manual i2cget
```

## 7. Duplicate DTS blocks -> dtc "duplicate property"
The first attempt appended a **bare** enable block:
```dts
&i2c14 { status = "okay"; clock-frequency = <400000>; };
```
The consolidated fragment is self-contained and also sets `status`/`clock-frequency`. If you
append it on top of the bare block, you get **two `&i2c14` references both setting
`clock-frequency`** -> duplicate-property build error.
- `build-spen-vm.sh` refuses to append if it sees an existing `&i2c14 { ... }` without
  `digitizer@56`; restore the pre-edit DTS (`.pre-i2c14` / `.pre-spen`) and rerun, **or** delete
  the bare block first.
- If `digitizer@56` already exists the script keeps it but strips stale invert/swap flags.

## 8. Stale orientation flags survive a "guarded" append
A guard like `grep -q wacom_ldo_en:` skips the whole append, so an earlier digitizer with wrong
`x-invert`/`xy-switch` stays wrong. Both scripts here **always** run
`sed -i '/samsung,x-invert;/d; /samsung,y-invert;/d; /samsung,xy-switch;/d'` to pin the final
orientation.

## 9. Samsung overlay properties that the simple driver ignores
The stock `dtbo` `wacom@56` node has extras (`wacom,fw_path = "epen/w9021_gts5l.fw"`,
`boot_addr`, `use_garage`, `module_ver`, `pdct-gpio` gpio 53, `ic_type 0x233d`, etc.). The
read-only `gts7fe_w9021` driver does **not** use firmware upload or pen-detect; the working
fragment wires only IRQ (5), FWE (11) and supply. Don't copy the whole Samsung node expecting it
to work.

## 10. Module/KVER mismatch
- `vermagic` must match the running kernel (`6.12.0 SMP preempt mod_unload aarch64`). Install to
  `/lib/modules/$(uname -r)/kernel/drivers/input/touchscreen/`, then `depmod -a`.
- If `uname -r` differs from the tree you built, the module won't load.

## 11. Kernel build prerequisites
- You need an **already-configured/built** tree (`Module.symvers` present) so
  `make ARCH=arm64 dtbs modules` works. `scripts/config --file .config -m ...` then
  `make ARCH=arm64 olddefconfig` before building.
- The patch-extraction regex depends on the upstream patch layout; if it changes, extraction
  fails loudly (good) — don't silently reuse a stale `.c`.
- The review script rewrites `gts7fe_w9021.c` from the patch each run; local driver edits would
  be overwritten (orientation lives in the DTS, so this is intentional).

## 12. Deployment / reboot hygiene
- Back up the current DTB to `sm8150-prev.dtb` and write `loader/entries/fedora-prev.conf`
  **before** overwriting, so you can boot the previous DTB from the boot menu.
- `sync`, **unmount, and `losetup -d` before `systemctl reboot`** — don't rely on an `EXIT` trap
  surviving a reboot.
- The manual flow used `/tmp/new.dtb` and `rm -f`; the reviewed script cleans up after itself.

## 13. Display safety
Do **not** change `simpledrm` resolution/refresh/scale in KDE while validating the pen. Keep
`abl xbl tz hyp aop modem efs sec_efs persist PIT` untouched.
