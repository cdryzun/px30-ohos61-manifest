# PX30 OpenHarmony 6.1.1 LTS source and artifact record

[cdryzun](https://github.com/cdryzun) · 2026-12-27 · [px30-ohos61-manifest](https://github.com/cdryzun/px30-ohos61-manifest)

[0. Build](#0-build) | [1. Revisions](#1-revisions) | [2. Artifacts](#2-artifacts)

## 0. Build

`v6.1.1-lts-r3` targets the PX30 MINI EVB V1.0 with ST7703, API 23, ARM32 userspace and Linux 6.6.101 arm64. The build log reports `px30_evb build success` and `All rules passed` for `deps_guard`. The separate `startup_guard` check reports five `NOT ALLOWED` entries for `load_access_token_id`, DAC memory, the `quickfix` user and group, and two library allowlist checks. SELinux runs in permissive mode.

The pins below capture the source after the build. Clean-wipe cold boot of `PX30-OHOS6.1LTS-panfrost-r3-update.img` on PX30 MINI EVB V1.0 is verified (Mali-G31 Panfrost desktop, RK809 Capture, Wi-Fi scan, `faultlogger=0`, `oom_kill=0`; open issues: AP6212A BT `ttyS1 set divisor fail` regression, Station 1 PCB `GPIO2_B1`/`U9500`-`U9501` fault). A clean network sync and rebuild from these pins remains unverified.

## 1. Revisions

All 505 SDK projects were at `OpenHarmony-v6.1.1-LTS`. Of the 30 projects with working tree differences, 22 had only build or dependency changes. Eight have [source patches](patches/README.md). Two more repositories supply the board and product files. `default.xml` includes `ohos/ohos.xml`, `chipsets/all.xml` and `chipsets/px30_evb.xml`. The SoC pin comes through `chipsets/dayu200/dayu200.xml`.

| SDK path | Repository | Upstream commit | Pinned commit |
| --- | --- | --- | --- |
| `build` | `px30-ohos61-build` | `d09bc080c463724bbe7b2fcf207b69a6af05f519` | `34ab49330210a313c93b254a159ab2b136b8718c` |
| `base/startup/init` | `px30-ohos61-base_startup_init` | `a30a0156a0412e7d2d57e24ed6cb0a92c7232e43` | `9059164a61e593a9ffb38bcda50054a01ea365a6` |
| `device/soc/rockchip` | `px30-ohos61-device_soc_rockchip` | `8131a114efad237b228d89f8acea729eec8344c6` | `f98d59ee89ba6652e399049f788fac1bb6336452` |
| `foundation/communication/wifi` | `px30-ohos61-foundation_communication_wifi` | `04047cae0024016ed53c550ce2ca7d016230f15f` | `bb28badf226641ce0005bd3ba779d0f9f16b9c65` |
| `foundation/graphic/graphic_2d` | `px30-ohos61-graphic_2d` | `bffb66fba79192e0b41973778519f90088ac8c4a` | `3457cf657875eeeb7899ace5dc191a515476d04e` |
| `third_party/libjpeg-turbo` | `px30-ohos61-third_party_libjpeg_turbo` | `5b3734acd569a140d1876dadfa56862453cbdd62` | `d2b854520033ecea625a9aa4c4179769105d2d06` |
| `kernel/linux/config` | `px30-ohos61-kernel_linux_config` | `b3b90d695566917e19834ff47766d1de6c01c6b4` | `4eb13f813177a617d02831b2a9e63b7a4ce89933` |
| `device/board/rockchip` | `px30-ohos61-device_board_rockchip` | New repository | `ae2a9e5adb5c30f7f8a80f5d19f9ddc6dfb996c3` |
| `vendor/rockchip` | `px30-ohos61-vendor_rockchip` | New repository | `60e5c881f5196df92f233141ba0482386ab4c90b` |
| `third_party/mesa3d` | `px30-ohos61-third_party_mesa3d` | `387f7d7f95771b50de9ee8d3b3014063c4f30962` | `843c4f1d105f5a5eed5ad854e82473291ba3e408` |

The SoC snapshot omits `rk3588/hardware/gpu/lib/libmali-g610-ohos.so` (151198204 bytes). Patch 03 changes only the display source. The init JSON preserves upstream formatting and the boot animation source preserves upstream line endings. The pins exclude host executable-bit changes on `hvigorw`, generated lock files, caches, LFS materialization and third-party patches applied by the standard build.

The board repository carries the three NetCam patches, device tree, UART1 clock and RK809 capture changes. The product repository carries the AP6212A delay. The kernel configuration is in patch 07. The staged SoC and graphics repositories include local LFS objects for all six pointers.

## 2. Artifacts

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `boot_panfrost_r3.img` | 45834240 | `9342b993f909b05e3790be84441e66bf29d2683b3dcf11c4dbf7eb76f10ae60b` |
| `PX30-OHOS6.1LTS-panfrost-r3-update.img` | 4064025048 | `4063834aab6187c2cd3b60c5222a32f91d3a2b2555bb225ef8ddcde6550df7ea` |
| `PX30-OHOS6.1LTS-panfrost-r3-update.img.7z` | 524539900 | `c51a8d9cebf8435ce6f7f5085216c3ebb910527cf126d60455ba928e1f028f09` |
| `px30-ohos61-patches-v6.1.1lts-r3.tar.gz` | 59811 | `8cf67aa58006e993976d311d01d10a314e7f1a004de1202db9e6329c1eebda3e` |
| `px30-ohos61-yolo-gpu-bench-v6.1.1lts-r3.tar.7z` | 11901277 | `fc3d584c7afe15cc3a0607038a7c8c9e820cf76e5cdde4a8ad457f2adaedb743` |

The separate `px30-yolo-gpu.tar` stream contains 55367680 bytes. Its SHA-256 is `17dba74e7b626b2d5f917c7f62b2a73f12bc9bf92a5b30ec06adc85af0c83285`.

The published GitHub Release `SHA256SUMS.txt` lists only the three uploaded archive basenames so `sha256sum --check --strict SHA256SUMS.txt` passes directly after download. Compare the decompressed update image against the uncompressed SHA-256 in the table above via `7z x -so PX30-OHOS6.1LTS-panfrost-r3-update.img.7z | sha256sum`.

`packaging/mkbootimg_px30.py` reproduced the boot image byte for byte with the original `Image`, `ramdisk.img` and `resource.img`. Both 7z streams match the original input digests. Timestamps can differ across builds. Check each build against its own `build_provenance.json` and `SHA256SUMS.txt`.
