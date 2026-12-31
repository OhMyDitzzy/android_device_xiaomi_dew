#!/bin/sh
# SPDX-License-Identifier: Apache-2.0

set -eu

if [ "$#" -gt 1 ]; then
    printf '%s\n' 'Usage: sh device/xiaomi/dew/scripts/apply-mtkpower-vintf-fix.sh [android-root]' >&2
    exit 1
fi

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
android_root=${1:-.}
hardware_dir="$android_root/hardware/mediatek"
patch_file="$script_dir/../patches/hardware_mediatek/0001-mtkpower-use-vintf-fragment-module.patch"

if [ ! -f "$hardware_dir/aidl/mtkpower/Android.bp" ]; then
    printf '%s\n' 'ERROR - hardware/mediatek/aidl/mtkpower/Android.bp was not found.' >&2
    printf '%s\n' 'Run this script from the Android source root, or pass its path.' >&2
    exit 1
fi

if ! grep -Fq 'name: "vendor.mediatek.hardware.mtkpower-service.stub.vintf",' "$hardware_dir/aidl/mtkpower/Android.bp" ||
    ! grep -Fq 'src: "vendor.mediatek.hardware.mtkpower-service.stub.xml",' "$hardware_dir/aidl/mtkpower/Android.bp"; then
    printf '%s\n' 'ERROR - The standalone mtkpower VINTF fragment module was not found.' >&2
    printf '%s\n' 'No changes were made. Inspect the hardware/mediatek source revision.' >&2
    exit 1
fi

if git -C "$hardware_dir" apply --reverse --check "$patch_file" >/dev/null 2>&1; then
    printf '%s\n' 'OK - Perbaikan VINTF mtkpower sudah terpasang.'
elif git -C "$hardware_dir" apply --check "$patch_file"; then
    git -C "$hardware_dir" apply "$patch_file"
    printf '%s\n' 'OK - Duplikasi instalasi manifest mtkpower sudah diperbaiki.'
else
    printf '%s\n' 'ERROR - Patch does not match hardware/mediatek. No changes were made.' >&2
    printf '%s\n' 'Inspect aidl/mtkpower/Android.bp before continuing the build.' >&2
    exit 1
fi
