# Build OpenHarmony 6.1.1 LTS for the PX30 MINI EVB

[cdryzun](https://github.com/cdryzun) · 2026-12-27 · [px30-ohos61-manifest](https://github.com/cdryzun/px30-ohos61-manifest) · [简体中文](README.md)

[0. Scope](#0-scope) | [1. Prerequisites](#1-prerequisites) | [2. Build and package](#2-build-and-package)

## 0. Scope

`v6.1.1-lts-r3` targets the PX30 MINI EVB V1.0 with the ST7703 display. Linux 6.6.101 enables `CONFIG_DRM_PANFROST=y`. The build installs ARM32 Mesa 25.0.1 in `/system/lib`. The product selects the Mali-G31 by default. The render service reads `persist.graphic.force_cpu` at startup for CPU fallback.

R3 adds patches for the RMII reference clock, OV5695 and RKISP1. It sets UART1 to 24 MHz and waits 200 ms after AP6212A power-on. The RK809 capture HAL uses `Master Capture Volume` and `Mic Capture Gain`. A separate archive contains the YOLO and GPU benchmarks.

Ethernet link, camera frames and other peripheral results still need confirmation on this image. The build passed `deps_guard`. The separate `startup_guard` check reported five `NOT ALLOWED` entries.

Cold boot of this image remains `[PENDING_R3_COLD_BOOT_VERIFY]`. Earlier live deployment tests used a different environment. See [source revisions and checksums](PROVENANCE.md) and [the patch list](patches/README.md).

## 1. Prerequisites

Start in the manifest checkout on an x86_64 Linux OpenHarmony build host. Sync requires `repo`, Git and Git LFS. Install Meson 1.1.0 or later, Mako and PyYAML for the host Python 3. Packaging requires `afptool` and `rkImageMaker`.

```bash
set -eu
./scripts/build_px30_ohos61.sh --mode verify
./scripts/build_px30_ohos61.sh --mode preflight
./scripts/build_px30_ohos61.sh --workspace "$HOME/px30-r3" --dry-run
```

Expect 507 projects, ten PX30 pins and eight text patches. The preflight prints three versions. The dry run prints the planned commands.

## 2. Build and package

This is a local draft. Wait for the remote `v6.1.1-lts-r3` tag and all pinned commits before syncing. Use an empty workspace. An old `.px30_patched` marker can skip the kernel patches. Set `ROCKDEV_TOOLS` to the Rockchip tools directory. The pinned repositories already include all patches.

```bash
set -eu
: "${ROCKDEV_TOOLS:?Set ROCKDEV_TOOLS to the Rockchip tools directory}"
./scripts/build_px30_ohos61.sh --mode full --workspace "$HOME/px30-r3" --rockdev-tools "$ROCKDEV_TOOLS"
cd "$HOME/px30-r3/out/px30_release"
sha256sum --check SHA256SUMS.txt
```

Expect `OK` for both images. `build_provenance.json` records commit IDs and image hashes. For incremental work, run `--mode fast-rebuild`, then `--mode pack` with a fresh `--output-dir`. The board scripts, packaging tools and manifests use Apache-2.0. Upstream components retain their licenses.
