#!/usr/bin/env bash
# Post-build verification and artifact organization for WR30U / 360T7 minimal firmware.
set -euo pipefail

SRC_DIR="${1:-ImmortalWrt}"
PATCH_DIR="$SRC_DIR/package/mtk/drivers/mt_wifi/patches-7673"

echo "== Checking mt_wifi security patches =="
for p in 022-fix-saenguine.patch 023-fix-saenguine-2.patch; do
    if [ ! -f "$PATCH_DIR/$p" ]; then
        echo "ERROR: missing security patch $p" >&2
        exit 1
    fi
    echo "OK: $p"
done

FW_DIR=$(echo "$SRC_DIR/bin/targets/mediatek/mt7981")
if [ ! -d "$FW_DIR" ]; then
    echo "ERROR: firmware dir not found: $FW_DIR" >&2
    exit 1
fi

echo "== Checking required images =="
REQUIRED=(
    "*xiaomi*wr30u-stock*squashfs-sysupgrade.bin"
    "*xiaomi*wr30u-112m*squashfs-sysupgrade.bin"
    "*xiaomi*wr30u-112m*factory.bin"
    "*mt7981-360-t7*squashfs-sysupgrade.bin"
    "*mt7981-360-t7-108M*squashfs-sysupgrade.bin"
    "*mt7981-360-t7-108M*factory.bin"
)
for pattern in "${REQUIRED[@]}"; do
    # shellcheck disable=SC2086
    matches=($FW_DIR/$pattern)
    if [ ! -f "${matches[0]}" ]; then
        echo "ERROR: missing image pattern $pattern" >&2
        echo "Actual files:" >&2
        ls -1 "$FW_DIR"/*.bin >&2 || true
        exit 1
    fi
    echo "OK: $(basename "${matches[0]}")"
done

echo "== sha256sums =="
(cd "$FW_DIR" && sha256sum *.bin | tee sha256sums.txt)
if [ -n "${GITHUB_OUTPUT:-}" ]; then
    echo "FIRMWARE_DIR=$FW_DIR" >> "$GITHUB_OUTPUT"
fi
