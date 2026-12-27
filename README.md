# Rockchip PX30 MINI EVB OpenHarmony 6.1.1 LTS Manifest

[English](README.md) | [简体中文](README_zh.md)

Reproducible `repo` manifest, upstream patch set, Android `boot.img` packer, and one-click build script for porting **OpenHarmony 6.1.1 LTS** (API 23, Linux `6.6.101`) onto **Rockchip PX30 MINI EVB V1.0** (`4x Cortex-A35`, `1.9 GiB` DDR3 RAM, `14.6 GiB` eMMC, `5.5"` ST7703 `720x1280` MIPI DSI display).

Prebuilt flashable firmware and patch archives are published in [cdryzun/px30-openharmony-st7703](https://github.com/cdryzun/px30-openharmony-st7703).

## Hardware Verification Matrix

| Subsystem | Status | Verified Behavior |
| :--- | :--- | :--- |
| Boot & Kernel | Verified | U-Boot `2017.09` boots Android `boot.img` v0 into Linux `6.6.101`, mounts eMMC (`ff390000.mmc`), zero kernel panic/oops/spinlock |
| ST7703 `720x1280` MIPI Display | Verified | Auto-lights on zero-manual-patch cold boot (`&route_dsi` disabled), CPU Skia rasterization (`const.product.cpu_render=true`) renders lockscreen, desktop, Settings, and system apps cleanly |
| Goodix GT5688 Touch (`1-0014`) | Verified | `720x1280` 1:1 coordinate alignment, swipe unlock and UI navigation verified |
| PWM Backlight (`pwm1`) | Verified | Runtime brightness scaling verified (`50 / 150 / 220`) |
| AP6212A Wi-Fi (`bcmdhd_wifi6`) | Verified | OTP MAC fallback prevents `-21` bricking on MAC randomization, scans 30+ 2.4 GHz APs, associates via OHOS Settings UI, acquires DHCP IPv4 and pings gateway |
| AP6212A Bluetooth (`/dev/ttyS1`) | Verified | PIO mode (`&uart1` DMA removed), `1500000` baud, downloads `BCM4343A1.hcd`, reads OTP BD_ADDR, `Bt/Ble: enabled`, discovers nearby Bluetooth devices |
| RK809 ALSA Audio (`card0`) | Verified | `rockchiprk809` registered via `audio_host`, streams `44.1 kHz S16_LE 2ch` PCM without errors (physical speaker/headphone output not audibly inspected remotely) |
| 1.9 GiB RAM + 1 GiB ZRAM | Verified | Clean boot leaves `1,241 MB` free (`0` ZRAM used), multi-app switching leaves `479~728 MB` free, `0` OOM kills, `0` zombies, `0` faultlogger crashes |
| USB OTG (`hdc`), USB Host, UART5 | Verified | `ff300000.usb` HDC stable; EHCI/OHCI controllers and `/dev/ttyS5` present |
| Timezone & Clock | Verified | `Asia/Shanghai`, 24-hour clock, China NTP mirrors preconfigured |

### Known Hardware and Architecture Boundaries

- **Mali-G31 GPU (`0x07000903`)**: No OHOS musl `libmali` binary exists for PX30 Bifrost G31, and OpenHarmony 6.1 LTS Mesa `25.0.1` `platform_ohos.c` lacks a Panfrost KMS/DRM backend. All UI rendering intentionally runs on runtime CPU Skia rasterization (`const.product.cpu_render=true`).
- **TF Card (`sdmmc`)**: Shares `gpio1-26` with UART2 debug serial (`ttyFIQ0`, `1500000` baud). `sdmmc` is disabled in DTS to preserve serial console logging; the board boots entirely from onboard `14.6 GiB` eMMC.
- **MIPI Camera (OV5695) and RJ45 Ethernet (RMII `eth0`)**: Excluded in this release due to known board DIP-switch/hardware faults on the test unit.
- **VPU / RGA2**: `/dev/rga` and `/dev/mpp_service` are not brought up in this release (`rga_iommu_bind` unavailable on PX30 Linux 6.6).

## Repository Layout

- `default.xml`, `ohos/`, `chipsets/`: Repo manifest pinning all 507 projects (498 upstream `OpenHarmony-v6.1.1-LTS` + 9 PX30 repositories locked to exact commit SHAs).
- `patches/`: All 7 clean pure-text unified diffs against upstream `OpenHarmony-v6.1.1-LTS` (`git apply --check` verified).
- `packaging/`: Verified `parameter.txt`, `package-file`, and bit-exact `mkbootimg_px30.py`.
- `scripts/build_px30_ohos61.sh`: One-click sync, prebuilts, compile, pack, and provenance script.
- `PROVENANCE.md`: Exact commit SHAs, build metadata, and artifact SHA-256 ledger.

## One-Click Build and Reproduction

Prerequisites on Ubuntu 22.04 x86_64 host/container: `repo`, `git`, `git-lfs`, `python3`, `ccache`, standard OpenHarmony 6.1 build dependencies, plus Rockchip `afptool` and `rkImageMaker` (for final `update.img` packaging).

```bash
git clone https://github.com/cdryzun/px30-ohos61-manifest.git
cd px30-ohos61-manifest

# 1. Verify manifest XML and patch hygiene
./scripts/build_px30_ohos61.sh --mode verify

# 2. Preview all planned commands without touching disk
./scripts/build_px30_ohos61.sh --mode full --workspace /path/to/px30-ohos61-sdk --dry-run

# 3. Run full end-to-end sync, prebuilts, build, and update.img packaging
./scripts/build_px30_ohos61.sh --mode full --workspace /path/to/px30-ohos61-sdk --rockdev-tools /path/to/rockdev/tools --jobs "$(nproc)"
```

Incremental rebuilds after local kernel or userspace edits:

```bash
./scripts/build_px30_ohos61.sh --mode fast-rebuild --workspace /path/to/px30-ohos61-sdk
./scripts/build_px30_ohos61.sh --mode pack --workspace /path/to/px30-ohos61-sdk --rockdev-tools /path/to/rockdev/tools
```

Every `--mode pack` run writes `SHA256SUMS.txt` and `build_provenance.json` (manifest commit SHA, all 9 PX30 repository SHAs, `boot.img` and `update.img` byte sizes and SHA-256 digests) for end-to-end traceability.

## License

Board scripts, packaging utilities, and manifest files follow Apache-2.0. Upstream OpenHarmony components and Linux kernel code retain their respective upstream licenses.
