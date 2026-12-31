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

## MediaTek power VINTF fix

Evolution X `hardware/mediatek` revision
`8cea4863e395c6063cc9030630cdce68e0f38d10` installs the mtkpower manifest
through both the service's `vintf_fragments` property and a standalone
`vintf_fragment` module. Kati reports duplicate commands for
`vendor.mediatek.hardware.mtkpower-service.stub.xml`.

After syncing the source, run the included patch helper from the Android
source root before building.

```sh
sh device/xiaomi/dew/scripts/apply-mtkpower-vintf-fix.sh
```

The patch switches the service to `vintf_fragment_modules` while retaining
the service and its manifest. Running the helper again reports that the fix
is already applied. It stops without applying changes when the source does
not match the patch. The change remains local to `hardware/mediatek`. Check
that repository's diff before future source updates and run the helper again
after syncing. Keep the `out` directory when resuming the build.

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

## Platform 202604 Type-C SELinux label

The platform policy in Evolution X `system_sepolicy` revision
`d615f412583f0fc051ef6969fd1e6d07dcca343b` labels `/sys/class/typec` as
`sysfs_typec` in `compat/plat_sepolicy_genfs_202604.cil`. MediaTek policy
revision `0aca6acb8e31edd7c8877006d9a1947b718e9116` labels the same path as
`sysfs_usb_nonplat`. These duplicate `genfscon` entries stop
`precompiled_sepolicy` compilation.

After updating this device tree, run the included helper from the Android
source root before resuming the build.

```sh
sh device/xiaomi/dew/scripts/apply-typec-genfs-fix.sh
```

The helper requires the platform's `sysfs_typec` label and removes only the
duplicate entry in `device/mediatek/sepolicy_vndr/base/vendor/genfs_contexts`.
It reports success when that entry is already absent and refuses a patch
that does not match the source. The change remains local to the MediaTek
policy repository; review its diff before syncing and rerun the helper after
source updates. Keep `out` when resuming the build. This fix has not been
tested in a build or on a device.

```
#
# Copyright (C) 2026 plrine.
#
# SPDX-License-Identifier: Apache-2.0
#
```
