Device Tree for Redmi 15C/Poco C85 (dew)
==========================================

The Redmi 15C/Poco C85 (codenamed _"dew"_) is a low-end smartphone from Xiaomi.
It was released in August 2025.

| Basic                   | Spec Sheet                                                                                                                     |
| -----------------------:|:------------------------------------------------------------------------------------------------------------------------------ |
| CPU                     | Octa-core (2x2.0 GHz Cortex-A75 & 6x1.8 GHz Cortex-A55)                                                 |
| Chipset                 | MediaTek MT6768 Helio G81-Ultra (12 nm)                                                                                       |
| GPU                     | Mali-G52 MC2                                                                                                                   |
| Memory                  | 4/6/8 GB RAM                                                                                                                     |
| Shipped Android Version | 15.0                                                                                                                           |
| Storage                 | 64/128/256 GB                                                                                                                    |
| Battery                 | Non-removable Li-Po 5160 mAh battery 18W                                                                                           |
| Display                 | IPS LCD 120Hz, 450 nits (typ), 600 nits (HBM)                               |
| Camera (Back)(Main)     | 50 MP, f/1.8, 28mm (wide), PDAF                                                                                 |
| Camera (Front)          | 8 MP                                                                                                                          |

## Device picture
![dew](https://fdn2.gsmarena.com/vv/bigpic/xiaomi-redmi-15c-4g.jpg)

## Display AIDL dependency

The stock display service and `libdisplayfeatureservice` require
`vendor.xiaomi.hardware.displayfeature_aidl-V2-ndk.so`. Keep this library in
`proprietary-files.txt` and regenerate the vendor makefiles after extraction.

The stock callback uses a `oneway` method with two integer and three float
arguments. The displayfeature AIDL V2 interface in Evolution X's
`hardware/xiaomi` uses a synchronous method with two integer and two float
arguments and a float return value. These interfaces have different ABIs.
Preserve the stock library and its dependency name when updating the blobs.

## Build fixes included in synced source

The two cross-repository build fixes are committed directly to these forks:

| Source repository | Branch | Fix commit |
| --- | --- | --- |
| `OhMyDitzzy/hardware_mediatek` | `evox-12.5` | `35d8f96` |
| `OhMyDitzzy/device_mediatek_sepolicy_vndr` | `evox-12.5` | `472fb7e` |

The power service references its standalone VINTF fragment module through
`vintf_fragment_modules`, so only one rule installs the manifest. The vendor
policy omits the duplicate `/class/typec` entry and uses the `sysfs_typec`
label provided by platform genfs policy 202604.

Both `evolution.dependencies` and `manifests/dew.xml` select these forks.
The old patch files and application helpers have been removed. The source
files in the forks are byte-for-byte identical to the results of those
patches. The maintainer reports a successful ROM build with these fixes;
boot and hardware operation still require device testing.

Validation also exercised an actual Repo sync from the original MediaTek
repositories to the published forks, preserving Git directories and stashes
of tracked and untracked edits. A repeated sync succeeded without helpers.
Repo's manifest parser resolved all six projects with the same URLs and
branches as the dependency file.

## Wi-Fi configuration

The `wpa_supplicant.conf` module from `hardware/mediatek/wlan/config` owns
`vendor/etc/wifi/wpa_supplicant.conf`. The device tree selects that module and
copies only `p2p_supplicant_overlay.conf` and `wpa_supplicant_overlay.conf`.
Copying a second base configuration to the same destination causes Kati to
report duplicate commands.

This uses the shared MediaTek base configuration, including `pmf=1`,
`ctrl_interface=wlan0`, `rsn_overriding=1`, and `beacon_prot=1` in the audited
`cnb` revision. The previous device base configuration used `pmf=0` and did
not specify the other three settings. Both device overlays are unchanged.
Wi-Fi operation still needs testing on a completed build.

## Build from synced source

After initializing the Evolution X `cnb` manifest, install the dew local
manifest below. It includes the device tree, kernel, vendor, fixed MediaTek
repositories, and Xiaomi hardware. Run these commands one at a time in Bash,
stopping if a command fails.

```bash
cd "$HOME/android/evox"
mkdir -p .repo/local_manifests
curl --fail --location --retry 3 \
    https://raw.githubusercontent.com/OhMyDitzzy/android_device_xiaomi_dew/evox-12.5/manifests/dew.xml \
    --output .repo/local_manifests/dew.xml
repo sync -c -j4 --no-clone-bundle --no-tags --fail-fast
source build/envsetup.sh
lunch lineage_dew-cp2a-userdebug
set -o pipefail
m -j4 evolution 2>&1 | tee -a "$HOME/evox-dew-build.log"
```

On subsequent sessions, use the same manifest, sync when updating sources,
then run `source build/envsetup.sh`, `lunch`, and `m` as above. No separate
patch application is needed after syncing. Keep the same lunch variant;
use `lineage_dew-cp2a-user` if that was the previous build's variant.

### Move an existing server checkout to the fixed forks

Updating only this device tree leaves existing MediaTek checkouts pointing
at their old sources. Install the new local manifest once. The following
commands back up the old manifests and stash local MediaTek changes before
syncing. Keep the stashes for review, particularly if they contain edits
beyond the two former patches. Do not restore the old patches over the
integrated fixes.

```bash
cd "$HOME/android/evox"
backup_dir="$HOME/evox-dew-manifests-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_dir"
cp -a .repo/local_manifests "$backup_dir/"
git -C device/xiaomi/dew pull --ff-only https://github.com/OhMyDitzzy/android_device_xiaomi_dew.git evox-12.5
git -C hardware/mediatek stash push --include-untracked -m before-dew-integrated-fixes
git -C device/mediatek/sepolicy_vndr stash push --include-untracked -m before-dew-integrated-fixes
cp device/xiaomi/dew/manifests/dew.xml .repo/local_manifests/dew.xml
repo sync -c -j4 --no-clone-bundle --no-tags --fail-fast device/xiaomi/dew hardware/mediatek device/mediatek/sepolicy_vndr
git -C hardware/mediatek log -1 --oneline
git -C device/mediatek/sepolicy_vndr log -1 --oneline
```

A `No local changes to save` message is normal. If Git reports conflicting
local changes or Repo reports duplicate project paths, stop and review them.
Use only one local manifest entry for each path. The two MediaTek projects
retain their original project names while the `dew` remote selects the
fixed forks. Their heads should include `35d8f96` and `472fb7e`, respectively.

Keep `out` and resume with the environment, lunch, and build commands above.
To record all source revisions after a successful sync, run:

```bash
repo manifest -r -o "$HOME/evox-dew-$(date +%Y%m%d-%H%M%S).xml"
```

The fork branches hold the two MediaTek fixes; they do not pin the rest of
Evolution X. Keep a revision manifest to reproduce a specific ROM version.

```
#
# Copyright (C) 2026 plrine.
#
# SPDX-License-Identifier: Apache-2.0
#
```
