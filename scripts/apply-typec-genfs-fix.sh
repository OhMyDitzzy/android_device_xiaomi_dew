#!/bin/sh
# SPDX-License-Identifier: Apache-2.0

set -eu

if [ "$#" -gt 1 ]; then
    printf '%s\n' 'Usage: sh device/xiaomi/dew/scripts/apply-typec-genfs-fix.sh [android-root]' >&2
    exit 1
fi

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
android_root=${1:-.}
policy_dir="$android_root/device/mediatek/sepolicy_vndr"
genfs_file="$policy_dir/base/vendor/genfs_contexts"
platform_file="$android_root/system/sepolicy/compat/plat_sepolicy_genfs_202604.cil"
patch_file="$script_dir/../patches/device_mediatek_sepolicy_vndr/0001-genfs-drop-duplicate-typec-label.patch"

if [ ! -f "$genfs_file" ] || [ ! -f "$platform_file" ]; then
    printf '%s\n' 'ERROR - MediaTek vendor policy or platform genfs policy 202604 was not found.' >&2
    printf '%s\n' 'Run this script from the Android source root, or pass its path.' >&2
    exit 1
fi

if ! grep -Fq '(genfscon sysfs "/class/typec" (u object_r sysfs_typec ' "$platform_file"; then
    printf '%s\n' 'ERROR - Platform policy does not provide the expected /class/typec label.' >&2
    printf '%s\n' 'No changes were made. Inspect the system/sepolicy source revision.' >&2
    exit 1
fi

if ! grep -Eq '^[[:space:]]*genfscon[[:space:]]+sysfs[[:space:]]+/class/typec[[:space:]]' "$genfs_file"; then
    printf '%s\n' 'OK - Aturan genfscon /class/typec MediaTek sudah tidak ada; label mengikuti platform.'
elif git -C "$policy_dir" apply --check "$patch_file"; then
    git -C "$policy_dir" apply "$patch_file"
    printf '%s\n' 'OK - Duplikasi genfscon /class/typec MediaTek sudah diperbaiki.'
else
    printf '%s\n' 'ERROR - Patch does not match device/mediatek/sepolicy_vndr. No changes were made.' >&2
    printf '%s\n' 'Inspect base/vendor/genfs_contexts before continuing the build.' >&2
    exit 1
fi
