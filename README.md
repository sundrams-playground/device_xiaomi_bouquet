Bouquet is one Project Infinity X build for several Xiaomi SDM636 phones:

| Codename | Device                  |
| -------- | ----------------------- |
| tulip    | Xiaomi Redmi Note 6 Pro |
| whyred   | Xiaomi Redmi Note 5 Pro |

`lunch infinity_bouquet-userdebug` produces a single zip that installs
on every listed device.

## Source layout

Place this tree at `device/xiaomi/bouquet` in the Android source checkout. The board configuration, hardware modules,
SELinux policy, overlays, and proprietary file lists are all included here.
No separate common device tree or common vendor tree is required.

From this directory, run `./extract-files.py /path/to/dump` (or omit the
source to extract over adb). This generates the single vendor tree at
`vendor/xiaomi/bouquet`. Run `./setup-makefiles.py` to regenerate its build
files after editing the proprietary file lists. Both require
`tools/extract-utils` and `prebuilts/extract-tools` in the Android checkout.

The kernel at `kernel/xiaomi/sdm660` and the platform dependencies referenced
by the build files are still required.

## How one build covers several devices

- `devices/variants.inc` lists the devices. The first entry is the default
  when the device cannot be identified.
- One kernel serves every device. It is built from `sdm660_defconfig` and each
  device's `<device>.config`, appends every device's DTB (the bootloader picks
  the right one by board-id) and selects board code from `androidboot.hwdevice`.
- At boot, libinit identifies the device from `ro.boot.hwdevice`, sets the
  device, model and fingerprint props, and publishes `ro.boot.bouquet_device`.
  init then imports `/vendor/etc/init/bouquet/<device>.rc` from `devices/<device>`.
- Device-only blobs are listed in `proprietary-files-<device>.txt` and installed
  under `vendor/.../bouquet/<device>/`. Non-executable ones are bind-mounted over
  the shared path at early-init (`devices/blob-mounts.awk`); executables are
  started from their own path by overriding the service in the device rc.
- Device-only overlays use `requiredSystemPropertyName="ro.boot.bouquet_device"`.

To add a device: add it to `devices/variants.inc`, create `devices/<device>/`
(`device.mk`, `init.<device>.rc`), make the kernel build and detect it and
list its blobs.

## Infinity X source patches

After syncing Infinity X 17, run `source build/envsetup.sh` from the Android
source root. Bouquet's `vendorsetup.sh` applies the bundled source patches to
their respective projects and skips patches that are already applied.

If your checkout uses a vendor setup allowlist, add
`device/xiaomi/bouquet/vendorsetup.sh` to the existing list or run the script
directly from the Android source root:

```bash
bash device/xiaomi/bouquet/vendorsetup.sh
```

The updater feed uses an Infinity X JSON object with a `response` array.
Each update entry contains `timestamp`, `filename`, `md5`, `size`,
`download`, and `version`.

## Device specifications

| Device                  | Xiaomi Redmi Note 6 Pro                                     |
| ----------------------- | :---------------------------------------------------------- |
| SoC                     | Qualcomm SDM660 Snapdragon 636                              |
| CPU                     | 8x Qualcomm® Kryo™ 260 CPU                                  |
| GPU                     | Adreno 509                                                  |
| Memory                  | 4GB / 6GB RAM (LPDDR4X)                                     |
| Shipped Android version | 8.1.0                                                       |
| Storage                 | 64GB eMMC 5.1 flash storage                                 |
| MicroSD                 | Up to 256 GB                                                |
| Battery                 | Non-removable Li-Po 4000 mAh                                |
| Dimensions              | 157.9 x 76.4 x 8.3 mm                                       |
| Display                 | 2280 x 1080 (19:9), 6.26 inch                               |
| Rear camera 1           | 12 MP, f/1.9, 1/2.55", 1.4µm, dual pixel PDAF               |
| Rear camera 2           | 5 MP, f/2.2, 1.12µm, depth sensor                           |
| Front camera 1          | 20 MP, f/2.0, 0.9µm                                         |
| Front camera 2          | 2 MP, f/2.2, 1.75µm, depth sensor                           |


## Device picture

![Xiaomi Redmi Note 6 Pro](https://img.timesnownews.com/story/1544521578-Xiaomi_Redmi_Note_6_Pro_colours.jpg)

## Copyright

```
#
# Copyright (C) 2019 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
