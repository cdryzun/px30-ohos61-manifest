# PX30 MINI EVB OpenHarmony 6.1.1 LTS 源码清单与构建指南

[English](README.md) · [源码版本与制品摘要](PROVENANCE.md) · [纯文本补丁说明](patches/README.md) · [公网固件下载仓](https://github.com/cdryzun/px30-openharmony-st7703)

本仓库提供 **Rockchip PX30 MINI EVB V1.0**（5.5 寸 ST7703 `720x1280`）的 **OpenHarmony 6.1.1 LTS（`v6.1.1-lts-r3`）** 可复现 `repo` 清单（`default.xml`）、8 份纯文本上游补丁、字节级 `boot.img` 封包工具（`packaging/mkbootimg_px30.py`）和一键构建脚本（`scripts/build_px30_ohos61.sh`）。

## 0. 版本范围与实测状态

`v6.1.1-lts-r3` 锁定全部 507 个仓库（497 个上游 `OpenHarmony-v6.1.1-LTS` 标签仓 + 10 个 `github.com/cdryzun` PX30 固定提交仓）。

- **GPU 硬件渲染**：启用 Linux 6.6.101 `CONFIG_DRM_PANFROST=y`，恢复 DRM PRIME 导入导出，将 ARM32 Mesa 25.0.1 安装至 `/system/lib`，默认启用 Mali-G31 渲染，并支持通过 `persist.graphic.force_cpu=true` 启动回退至 CPU Skia。
- **外设与板级改动**：补齐 RK809 录音控件（`Master Capture Volume`、`Mic Capture Gain`）、`SCLK_MAC_REFOUT` 50 MHz 门控、`OV5695` PWDN/ID 校验、`rkisp1` 私有 UAPI 兼容补丁与 UART1 24 MHz 时钟固定。
- **冷启动实测结果**：`PX30-OHOS6.1LTS-panfrost-r3-update.img` 清盘冷启动直接点亮 Mali-G31 Panfrost 桌面（`faultlogger=0`、`oom_kill=0`、RK809 麦克风采音通过、Wi-Fi 扫描 10+ 热点）。预编整包与基准工具见 [v6.1.1-lts-r3 Release](https://github.com/cdryzun/px30-openharmony-st7703/releases/tag/v6.1.1-lts-r3)。
- **已知边界**：`deps_guard` 零报错，`startup_guard` 存在 5 条 `NOT ALLOWED` 记录；SELinux 运行在 `Permissive` 模式；`r2`/`r3` 的 AP6212A 蓝牙存在 `ttyS1 set divisor fail` 回归（蓝牙可用基线见 `v6.1.1-lts-r1`）；测试底板经三系统及 `/dev/mem` 实测确认存在 `GPIO2_B1` / `U9500`-`U9501` 硬件钳位，网口与摄像头待在健康底板复测。

## 1. 环境预检

在具备 `repo`、`git`、`git-lfs`、`meson >= 1.1.0`、Python 3（`mako`、`pyyaml`）以及 Rockchip `afptool` / `rkImageMaker` 的 Linux `x86_64` 编译环境中执行：

```bash
set -eu
git clone https://github.com/cdryzun/px30-ohos61-manifest.git
cd px30-ohos61-manifest
./scripts/build_px30_ohos61.sh --mode verify
./scripts/build_px30_ohos61.sh --mode preflight
./scripts/build_px30_ohos61.sh --workspace "$HOME/px30-r3" --dry-run
```

## 2. 全量同步、编译与封包

请使用全新空工作区，避免旧 `.px30_patched` 标记跳过板级内核补丁。清单锁定的仓库已包含全部 8 份上游改动，无需重复打 `patches/*.patch`。

```bash
set -eu
: "${ROCKDEV_TOOLS:?Set ROCKDEV_TOOLS to the Rockchip tools directory containing afptool and rkImageMaker}"
./scripts/build_px30_ohos61.sh --mode full --workspace "$HOME/px30-r3" --rockdev-tools "$ROCKDEV_TOOLS"
cd "$HOME/px30-r3/out/px30_release"
sha256sum --check SHA256SUMS.txt
```

增量编译可使用 `--mode fast-rebuild`，再通过 `--mode pack --output-dir <目录>` 单独封包。板级脚本、封包工具与清单采用 Apache-2.0 许可，上游仓库保持各自原有许可。

## 3. 固定提交与补丁索引

全部 10 个 PX30 仓库的上游基线、固定 SHA 与制品校验摘要见 [PROVENANCE.md](PROVENANCE.md)；在官方 `OpenHarmony-v6.1.1-LTS` 上单独应用 8 份纯文本补丁的方法见 [patches/README.md](patches/README.md)。
