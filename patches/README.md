# PX30 source patches for v6.1.1-lts-r3

[cdryzun](https://github.com/cdryzun) · 2026-12-27 · [px30-ohos61-manifest](https://github.com/cdryzun/px30-ohos61-manifest)

[0. Scope](#0-scope) | [1. Bases](#1-bases) | [2. Check](#2-check)

## 0. Scope

The pinned projects already contain these changes. Use the diffs on clean upstream checkouts only. The two new repositories and the SoC packaging exclusion are documented in [the revision table](../PROVENANCE.md#1-revisions).

Patch 07 enables the Ethernet PHY and camera drivers. The three kernel patches for the MAC clock, OV5695 and RKISP1 live in `device/board/rockchip/px30_evb/kernel/patches/`. The board build applies them after the Rockchip kernel patch. Use a new workspace so an existing `.px30_patched` marker cannot skip this step.

## 1. Bases

| Patch | SDK path | Upstream commit |
| --- | --- | --- |
| [01_build.patch](01_build.patch) | `build` | `d09bc080c463724bbe7b2fcf207b69a6af05f519` |
| [02_base_startup_init.patch](02_base_startup_init.patch) | `base/startup/init` | `a30a0156a0412e7d2d57e24ed6cb0a92c7232e43` |
| [03_device_soc_rockchip.patch](03_device_soc_rockchip.patch) | `device/soc/rockchip` | `8131a114efad237b228d89f8acea729eec8344c6` |
| [04_foundation_communication_wifi.patch](04_foundation_communication_wifi.patch) | `foundation/communication/wifi` | `04047cae0024016ed53c550ce2ca7d016230f15f` |
| [05_foundation_graphic_graphic_2d.patch](05_foundation_graphic_graphic_2d.patch) | `foundation/graphic/graphic_2d` | `bffb66fba79192e0b41973778519f90088ac8c4a` |
| [06_third_party_libjpeg_turbo.patch](06_third_party_libjpeg_turbo.patch) | `third_party/libjpeg-turbo` | `5b3734acd569a140d1876dadfa56862453cbdd62` |
| [07_kernel_linux_config_px30_evb.patch](07_kernel_linux_config_px30_evb.patch) | `kernel/linux/config` | `b3b90d695566917e19834ff47766d1de6c01c6b4` |
| [08_third_party_mesa3d.patch](08_third_party_mesa3d.patch) | `third_party/mesa3d` | `387f7d7f95771b50de9ee8d3b3014063c4f30962` |

## 2. Check

Run this example in the manifest checkout. Set `SDK` to the clean source root. Both commands must succeed before applying the Mesa patch.

```bash
set -eu
: "${SDK:?Set SDK to the upstream checkout}"
test "$(git -C "$SDK/third_party/mesa3d" rev-parse HEAD)" = "387f7d7f95771b50de9ee8d3b3014063c4f30962"
git -C "$SDK/third_party/mesa3d" apply --check "$PWD/patches/08_third_party_mesa3d.patch"
```
