#!/usr/bin/env bash
# Build the Wacom W9021 S-Pen driver + DTB on the Fedora VM (aarch64 kernel tree).
# Reviewed version of the working procedure. Run inside the kernel tree setup.
#
#   ./spen/build-spen-vm.sh [LINUX_DIR]
#
# Outputs: drivers/input/touchscreen/gts7fe_w9021.ko, the dtb, and a timestamped
# snapshot with SHA256SUMS under ~/S6_vm_backup_20261212/.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINUX_DIR="${1:-$HOME/kernel-work/linux-6.12}"

PATCH_URL="https://raw.githubusercontent.com/taaglab/gts7fewifi-mainline/main/kernel/patches/0002-input-add-gts7fe-w9021.patch"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/gts6-spen"
PATCH_FILE="$CACHE/0002-input-add-gts7fe-w9021.patch"
DTS_REL="arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dts"
DTB_REL="arch/arm64/boot/dts/qcom/sm8150-samsung-gts6lwifi.dtb"
KO_REL="drivers/input/touchscreen/gts7fe_w9021.ko"
SNAP_DIR="$HOME/S6_vm_backup_20261212/spen-working-$(date +%Y%m%d-%H%M%S)"
FRAG="$HERE/spen-i2c14.dts"

cd "$LINUX_DIR"
mkdir -p "$CACHE"

echo "==> [1/5] Fetch driver patch (upstream: taaglab/gts7fewifi-mainline) =="
curl -fsSL "$PATCH_URL" -o "$PATCH_FILE"

echo "==> [2/5] Extract gts7fe_w9021.c + wire Kconfig/Makefile =="
python3 - "$PATCH_FILE" <<'PY'
import re, sys
patch_text = open(sys.argv[1], encoding="utf-8").read()
m = re.search(
    r"\+\+\+ b/drivers/input/touchscreen/gts7fe_w9021\.c\n@@[^\n]*\n(.*?)\ndiff --git",
    patch_text, re.S,
)
if not m:
    raise SystemExit("could not extract gts7fe_w9021.c from patch (format changed?)")
c_lines = [line[1:] for line in m.group(1).split("\n")]
open("drivers/input/touchscreen/gts7fe_w9021.c", "w", encoding="utf-8").write("\n".join(c_lines) + "\n")

k = "drivers/input/touchscreen/Kconfig"
s = open(k, encoding="utf-8").read()
if "config TOUCHSCREEN_GTS7FE_W9021" not in s:
    anchor = "config TOUCHSCREEN_WACOM_I2C\n"
    entry = ('config TOUCHSCREEN_GTS7FE_W9021\n'
             '\ttristate "Wacom W9021 S Pen digitizer (read-only)"\n'
             '\tdepends on I2C && OF\n'
             '\thelp\n'
             '\t  Read-only Wacom W9021 (Samsung S Pen) digitizer driver.\n\n')
    assert anchor in s, "Kconfig anchor TOUCHSCREEN_WACOM_I2C missing"
    open(k, "w", encoding="utf-8").write(s.replace(anchor, entry + anchor, 1))

mk = "drivers/input/touchscreen/Makefile"
s = open(mk, encoding="utf-8").read()
if "CONFIG_TOUCHSCREEN_GTS7FE_W9021" not in s:
    anchor = "obj-$(CONFIG_TOUCHSCREEN_WACOM_I2C)"
    assert anchor in s, "Makefile anchor TOUCHSCREEN_WACOM_I2C missing"
    i = s.index("\n", s.index(anchor)) + 1
    open(mk, "w", encoding="utf-8").write(
        s[:i] + "obj-$(CONFIG_TOUCHSCREEN_GTS7FE_W9021)\t+= gts7fe_w9021.o\n" + s[i:])
PY
wc -l drivers/input/touchscreen/gts7fe_w9021.c

scripts/config --file .config -m TOUCHSCREEN_GTS7FE_W9021
make ARCH=arm64 olddefconfig >/dev/null

echo "==> [3/5] Add the S Pen overlay (single, duplicate-safe) =="
if grep -q 'digitizer@56' "$DTS_REL"; then
    echo "    digitizer@56 already present; keeping the block."
elif grep -qE '^&i2c14[[:space:]]*\{' "$DTS_REL"; then
    echo "ERROR: '$DTS_REL' already has a bare '&i2c14 { ... }' block" >&2
    echo "       (e.g. from an earlier enable-only edit). Two '&i2c14' blocks that" >&2
    echo "       both set status/clock-frequency cause a duplicate-property error." >&2
    echo "       Restore the pre-edit DTS (or remove that block) and re-run." >&2
    exit 1
else
    cp "$DTS_REL" "$DTS_REL.pre-spen"
    cat "$FRAG" >> "$DTS_REL"
fi

# FINAL WORKING ORIENTATION: no invert / no swap. (Driver defaults already map
# raw top-left -> (0,0); inverts subtract from max; xy-switch swaps axes.)
sed -i '/samsung,x-invert;/d; /samsung,y-invert;/d; /samsung,xy-switch;/d' "$DTS_REL"
grep -n -A14 'digitizer@56' "$DTS_REL"

echo "==> [4/5] Build dtbs + modules =="
make ARCH=arm64 -j"$(nproc)" dtbs modules 2>&1 | tail -n 10
modinfo -F vermagic "$KO_REL"

echo "==> [5/5] Snapshot =="
mkdir -p "$SNAP_DIR"
cp -f "$KO_REL"  "$SNAP_DIR/gts7fe_w9021.ko"
cp -f "$DTB_REL" "$SNAP_DIR/sm8150-samsung-gts6lwifi.dtb"
cp -f "$DTS_REL" "$SNAP_DIR/sm8150-samsung-gts6lwifi.dts"
( cd "$SNAP_DIR" && sha256sum ./* > SHA256SUMS )
echo "snapshot: $SNAP_DIR"
md5sum "$KO_REL" "$DTB_REL"
