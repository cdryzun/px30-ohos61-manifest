# Build Provenance and Traceability

This file records the exact source revisions, kernel configuration, packaging parameters, and verified artifact digests for the `v6.1.1-lts-r1` release on Rockchip `PX30_MINI_EVB_V1.0`.

## 1. Software Baseline

- Upstream OpenHarmony tag: `refs/tags/OpenHarmony-v6.1.1-LTS` (reported in About Device as `OpenHarmony 6.1.0.47`, API 23)
- Userspace architecture: 32-bit `arm` (`cortex-a35`)
- Kernel version: Linux `6.6.101` (`arm64`, built with OpenHarmony Clang/LLVM `LLVM=1 LLVM_IAS=1`)
- Bootloader chain: Rockchip `px30_loader_v2.12.135.bin` (`MiniLoaderAll.bin`) + U-Boot `2017.09` + ATF `trust.img`
- Default timezone & clock: `Asia/Shanghai`, 24-hour format (`persist.global.is24Hour=true`), NTP servers `ntp.ntsc.ac.cn,1.cn.pool.ntp.org,pool.ntp.org`
- Render pipeline: Runtime CPU Skia rasterization (`const.product.cpu_render=true`)

## 2. Pinned Repository Revisions

All remaining 498 repositories in `default.xml` are pinned directly to upstream `refs/tags/OpenHarmony-v6.1.1-LTS`.

| Path | GitHub Repository | Upstream Base SHA | Pinned Commit SHA |
| :--- | :--- | :--- | :--- |
| `device/board/rockchip` | `cdryzun/px30-ohos61-device_board_rockchip` | new repository | `063d55ec353667260b0a2ab8e31b57650db88a13` |
| `vendor/rockchip` | `cdryzun/px30-ohos61-vendor_rockchip` | new repository | `770b3ce1db29f665d45c9b477177e60c5cdcd999` |
| `build` | `cdryzun/px30-ohos61-build` | `d09bc080c463724bbe7b2fcf207b69a6af05f519` | `34ab49330210a313c93b254a159ab2b136b8718c` |
| `base/startup/init` | `cdryzun/px30-ohos61-base_startup_init` | `a30a0156a0412e7d2d57e24ed6cb0a92c7232e43` | `9059164a61e593a9ffb38bcda50054a01ea365a6` |
| `device/soc/rockchip` | `cdryzun/px30-ohos61-device_soc_rockchip` | `8131a114efad237b228d89f8acea729eec8344c6` | `f98d59ee89ba6652e399049f788fac1bb6336452` |
| `foundation/communication/wifi` | `cdryzun/px30-ohos61-foundation_communication_wifi` | `04047cae0024016ed53c550ce2ca7d016230f15f` | `bb28badf226641ce0005bd3ba779d0f9f16b9c65` |
| `foundation/graphic/graphic_2d` | `cdryzun/px30-ohos61-graphic_2d` | `bffb66fba79192e0b41973778519f90088ac8c4a` | `c527b688dfcf3ee00a61aedceeb5537547b056f2` |
| `third_party/libjpeg-turbo` | `cdryzun/px30-ohos61-third_party_libjpeg_turbo` | `5b3734acd569a140d1876dadfa56862453cbdd62` | `d2b854520033ecea625a9aa4c4179769105d2d06` |
| `kernel/linux/config` | `cdryzun/px30-ohos61-kernel_linux_config` | `b3b90d695566917e19834ff47766d1de6c01c6b4` | `863ef99c83d4b325ffbaa041d0fe0179d25fafa5` |

## 3. Verified Release Artifacts (`v6.1.1-lts-r1`)

| Artifact | Exact Bytes | Size | SHA-256 |
| :--- | ---: | :--- | :--- |
| `boot.img` (Android bootimg v0) | `45,549,568` | `43.44 MiB` | `aaea654e5dca4f118fc26f99ac1f15d2fd35d4e328c4bf9f5365462724007174` |
| `PX30-OHOS6.1LTS-final-update.img` | `4,063,742,424` | `3,875.49 MiB` | `090e65adfa60cdf59afc99de3d71fcd8fd747e390e9e3190599bba2f47d37d1a` |
| `PX30-OHOS6.1LTS-final-update.img.7z` | `521,177,003` | `497.03 MiB` | `06aae48f9080c56dd92f5b978abae7817a09d7757f07edf3585d2f7c9322caa6` |
| `px30-ohos61-patches-v6.1.1lts-r1.tar.gz` | `44,943` | `43.89 KiB` | `972b7c54707c5f54e2a4b3668103c2e393b4b1ec440a4a067fa02c05da83dd93` |

Running `packaging/mkbootimg_px30.py` against the compiled `Image`, `ramdisk.img`, and `resource.img` reproduces `boot.img` bit-for-bit (`aaea654e5dca4f118fc26f99ac1f15d2fd35d4e328c4bf9f5365462724007174`). Running `scripts/build_px30_ohos61.sh --mode pack` emits `build_provenance.json` alongside `SHA256SUMS.txt` for every build.

Note: `cdryzun/px30-ohos61-device_soc_rockchip` prunes the unused 144.19 MiB `rk3588/hardware/gpu/lib/libmali-g610-ohos.so` binary from the upstream RK3588 tree to comply with GitHub 100 MiB object limits; all PX30 paths and `03_device_soc_rockchip.patch` remain identical.
