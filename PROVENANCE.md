# PX30 OpenHarmony 6.1.1 LTS source and artifact record

[cdryzun](https://github.com/cdryzun) · 2026-12-27 · [px30-ohos61-manifest](https://github.com/cdryzun/px30-ohos61-manifest)

[0. Build](#0-build) | [1. Revisions](#1-revisions) | [2. Artifacts](#2-artifacts)

## 0. Build

`v6.1.1-lts-r2` targets the PX30 MINI EVB V1.0 with ST7703, API 23, ARM32 userspace and Linux 6.6.101 arm64. The SDK build completed `deps_guard` with `./build.sh --product-name px30_evb --ccache --fast-rebuild`. The build environment provided Meson 1.6.1, Mako 1.4.3 and PyYAML 6.0.5.

The pins below capture the source after the build. A clean network sync and rebuild from these pins remains unverified. Cold boot of the packaged firmware remains `[PENDING_COLD_BOOT_VERIFY]`.

## 1. Revisions

All 505 SDK projects were at `OpenHarmony-v6.1.1-LTS`. Eight have [source patches](patches/README.md). Two more repositories supply the board and product files. `default.xml` includes `ohos/ohos.xml`, `chipsets/all.xml` and `chipsets/px30_evb.xml`. The SoC pin comes through `chipsets/dayu200/dayu200.xml`.

| SDK path | Repository | Upstream commit | Pinned commit |
| --- | --- | --- | --- |
| `build` | `px30-ohos61-build` | `d09bc080c463724bbe7b2fcf207b69a6af05f519` | `34ab49330210a313c93b254a159ab2b136b8718c` |
| `base/startup/init` | `px30-ohos61-base_startup_init` | `a30a0156a0412e7d2d57e24ed6cb0a92c7232e43` | `9059164a61e593a9ffb38bcda50054a01ea365a6` |
| `device/soc/rockchip` | `px30-ohos61-device_soc_rockchip` | `8131a114efad237b228d89f8acea729eec8344c6` | `f98d59ee89ba6652e399049f788fac1bb6336452` |
| `foundation/communication/wifi` | `px30-ohos61-foundation_communication_wifi` | `04047cae0024016ed53c550ce2ca7d016230f15f` | `bb28badf226641ce0005bd3ba779d0f9f16b9c65` |
| `foundation/graphic/graphic_2d` | `px30-ohos61-graphic_2d` | `bffb66fba79192e0b41973778519f90088ac8c4a` | `3457cf657875eeeb7899ace5dc191a515476d04e` |
| `third_party/libjpeg-turbo` | `px30-ohos61-third_party_libjpeg_turbo` | `5b3734acd569a140d1876dadfa56862453cbdd62` | `d2b854520033ecea625a9aa4c4179769105d2d06` |
| `kernel/linux/config` | `px30-ohos61-kernel_linux_config` | `b3b90d695566917e19834ff47766d1de6c01c6b4` | `1844c01fa11bac66c59d99302f655bb8fd4283f8` |
| `device/board/rockchip` | `px30-ohos61-device_board_rockchip` | New repository | `25b8e2c0c5fe283f1c856483fa68de59bba51789` |
| `vendor/rockchip` | `px30-ohos61-vendor_rockchip` | New repository | `cdc605b5e98ad72cf4d1aa1e57bbccc45727f7d5` |
| `third_party/mesa3d` | `px30-ohos61-third_party_mesa3d` | `387f7d7f95771b50de9ee8d3b3014063c4f30962` | `843c4f1d105f5a5eed5ad854e82473291ba3e408` |

The SoC snapshot omits `rk3588/hardware/gpu/lib/libmali-g610-ohos.so` (151198204 bytes). Patch 03 changes only the display source. The init JSON preserves upstream formatting and the boot animation source preserves upstream line endings. The pins exclude host executable-bit changes on `hvigorw`, generated lock files, caches, LFS materialization and third-party patches applied by the standard build.

## 2. Artifacts

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `boot_panfrost_r2.img` | 45686784 | `2530acc93fda4e10ed7e7410ba6d497bd2da191e40f61ebe10e4ec21de525f63` |
| `PX30-OHOS6.1LTS-panfrost-r2-update.img` | 4063879640 | `64c6ffa6fb3964dff9f00c9f5dc17cb643be7ff1b9046bc44fd94ed5718ff9a9` |
| `PX30-OHOS6.1LTS-panfrost-r2-update.img.7z` | 524544187 | `89dd6702908733637fcd5933ea297834d7d3f14b0f309645dd609b1f2ecf7d1f` |
| `px30-ohos61-patches-v6.1.1lts-r2.tar.gz` | 60298 | `4fdf9b9f459011268e1992d926082c136fffacddb7e08163a31109e480c3eaf4` |

`packaging/mkbootimg_px30.py` reproduced the boot image byte for byte with the original `Image`, `ramdisk.img` and `resource.img`. The 7z stream expands to the update image digest above. A separate build can carry different timestamps. Compare its own `build_provenance.json` and `SHA256SUMS.txt`.
