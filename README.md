# PX30 MINI EVB 的 OpenHarmony 6.1.1 LTS 构建指南

[cdryzun](https://github.com/cdryzun) · 2026-12-27 · [px30-ohos61-manifest](https://github.com/cdryzun/px30-ohos61-manifest) · [English](README_EN.md)

[0. 版本范围](#0-版本范围) | [1. 检查环境](#1-检查环境) | [2. 构建与封包](#2-构建与封包)

## 0. 版本范围

`v6.1.1-lts-r3` 面向使用 ST7703 屏幕的 PX30 MINI EVB V1.0。Linux 6.6.101 启用 `CONFIG_DRM_PANFROST=y`，ARM32 的 Mesa 25.0.1 安装到 `/system/lib`。产品默认使用 Mali-G31 渲染。`persist.graphic.force_cpu` 在渲染服务启动时读取，可用于回退到 CPU 渲染。

R3 增加 RMII 参考时钟、OV5695 和 RKISP1 补丁，固定 UART1 时钟为 24 MHz。AP6212A 上电后等待 200 ms。RK809 录音改用 `Master Capture Volume` 和 `Mic Capture Gain`。YOLO 与 GPU 基准程序单独打包。

网口载波、摄像头抓帧和其他外设仍需在这份整包上验证。构建日志中 `deps_guard` 通过，`startup_guard` 另有 5 条 `NOT ALLOWED` 记录。

整包冷启动实测状态为 `[PENDING_R3_COLD_BOOT_VERIFY]`。此前热部署的结果只适用于当时的环境。参见[源码版本与制品摘要](PROVENANCE.md)和[补丁说明](patches/README.md)。

## 1. 检查环境

在 Linux x86_64 的 OpenHarmony 编译环境中，进入本仓库根目录。同步需要 `repo`、Git 和 Git LFS。构建需要 Meson 1.1.0 或更高版本，主机 Python 3 应能导入 `mako` 和 `yaml`。封包需要 `afptool` 和 `rkImageMaker`。

```bash
set -eu
./scripts/build_px30_ohos61.sh --mode verify
./scripts/build_px30_ohos61.sh --mode preflight
./scripts/build_px30_ohos61.sh --workspace "$HOME/px30-r3" --dry-run
```

清单应包含 507 个项目、10 个 PX30 固定提交和 8 份文本补丁。预检应打印三个依赖的版本。演练只打印命令。

## 2. 构建与封包

等远端提供 `v6.1.1-lts-r3` 标签和全部固定提交后再同步。当前为本地暂存版。旧工作区的 `.px30_patched` 标记会使内核脚本跳过新补丁。使用空工作区，设置 `ROCKDEV_TOOLS` 指向工具目录。清单已包含补丁，无需重复应用。

```bash
set -eu
: "${ROCKDEV_TOOLS:?Set ROCKDEV_TOOLS to the Rockchip tools directory}"
./scripts/build_px30_ohos61.sh --mode full --workspace "$HOME/px30-r3" --rockdev-tools "$ROCKDEV_TOOLS"
cd "$HOME/px30-r3/out/px30_release"
sha256sum --check SHA256SUMS.txt
```

两个镜像都应显示 `OK`。`build_provenance.json` 记录本次构建的源码提交和镜像摘要。增量编译用 `--mode fast-rebuild`，随后用 `--mode pack --output-dir` 指定新的输出目录。板级脚本、封包工具和清单采用 Apache-2.0，上游代码保留原有许可。
