# PX30 MINI EVB OpenHarmony 6.1.1 LTS Build Manifest

[简体中文](README_zh.md) · [Provenance & Digests](PROVENANCE.md) · [Source Patches](patches/README.md) · [Firmware Releases](https://github.com/cdryzun/px30-openharmony-st7703)

Reproducible `repo` manifest (`default.xml`), 8 pure-text upstream patches, byte-exact `boot.img` packer (`packaging/mkbootimg_px30.py`), and one-click build script (`scripts/build_px30_ohos61.sh`) for building **OpenHarmony 6.1.1 LTS (`v6.1.1-lts-r3`)** with **Linux 6.6.101 Panfrost + ARM32 Mesa 25.0.1** on **Rockchip PX30 MINI EVB V1.0** (`5.5"` ST7703 `720x1280`).

## 0. Scope and Verified Status

`v6.1.1-lts-r3` pins 507 projects (497 upstream `OpenHarmony-v6.1.1-LTS` tags plus 10 pinned PX30 repositories under `github.com/cdryzun`).

- **GPU Rendering**: Enables `CONFIG_DRM_PANFROST=y`, restores DRM PRIME import/export, builds ARM32 Mesa 25.0.1 into `/system/lib`, defaults to Mali-G31 rendering, and supports `persist.graphic.force_cpu=true` startup fallback.
- **Audio & Board Drivers**: Adds RK809 Capture HAL controls (`Master Capture Volume`, `Mic Capture Gain`), `SCLK_MAC_REFOUT` 50 MHz clock gate, `OV5695` PWDN/ID patch, `rkisp1` private UAPI patch, and 24 MHz UART1 clock pinning.
- **Cold-Boot Verified**: Clean-wipe flash of `PX30-OHOS6.1LTS-panfrost-r3-update.img` boots straight to Mali-G31 Panfrost desktop (`faultlogger=0`, `oom_kill=0`, RK809 Capture verified, Wi-Fi scans 10+ APs). Prebuilt downloads are hosted at [cdryzun/px30-openharmony-st7703](https://github.com/cdryzun/px30-openharmony-st7703/releases/tag/v6.1.1-lts-r3).
- **Known Boundaries**: `deps_guard` passes with 0 errors; `startup_guard` logs 5 `NOT ALLOWED` entries; SELinux runs in `Permissive` mode; AP6212A Bluetooth on `r2`/`r3` has an open `ttyS1 set divisor fail` regression (working in `v6.1.1-lts-r1`); `eth0` and `OV5695` could not be validated end-to-end on Station 1 due to physical `GPIO2_B1` / `U9500`-`U9501` clamp fault confirmed across OpenHarmony, Debian 12, and Android 11.

## 1. Prerequisites and Preflight

Run inside a Linux `x86_64` OpenHarmony build container with `repo`, `git`, `git-lfs`, `meson >= 1.1.0`, Python 3 (`mako`, `pyyaml`), and Rockchip `afptool` + `rkImageMaker`:

```bash
set -eu
git clone https://github.com/cdryzun/px30-ohos61-manifest.git
cd px30-ohos61-manifest
./scripts/build_px30_ohos61.sh --mode verify
./scripts/build_px30_ohos61.sh --mode preflight
./scripts/build_px30_ohos61.sh --workspace "$HOME/px30-r3" --dry-run
```

## 2. Full Sync, Build, and Pack

Use a clean empty workspace so no stale `.px30_patched` marker skips board kernel patches. The pinned repositories already contain all 8 upstream patches; do not apply `patches/*.patch` a second time.

```bash
set -eu
: "${ROCKDEV_TOOLS:?Set ROCKDEV_TOOLS to the Rockchip tools directory containing afptool and rkImageMaker}"
./scripts/build_px30_ohos61.sh --mode full --workspace "$HOME/px30-r3" --rockdev-tools "$ROCKDEV_TOOLS"
cd "$HOME/px30-r3/out/px30_release"
sha256sum --check SHA256SUMS.txt
```

Incremental rebuilds can use `--mode fast-rebuild` followed by `--mode pack --output-dir <dir>`. Board scripts, packaging tools, and manifests are licensed under Apache-2.0; upstream repositories retain their original licenses.

## 3. Pinned PX30 Repositories

See [PROVENANCE.md](PROVENANCE.md) for exact upstream base commits, pinned commits, and artifact SHA-256 digests, and [patches/README.md](patches/README.md) for applying the 8 pure-text patches onto vanilla `OpenHarmony-v6.1.1-LTS`.
