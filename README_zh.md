# Rockchip PX30 MINI EVB OpenHarmony 6.1.1 LTS 构建清单仓

[English](README.md) | [简体中文](README_zh.md)

本仓库提供面向 **Rockchip PX30 MINI EVB V1.0**（4 核 Cortex-A35、`1.9 GiB` DDR3 内存、`14.6 GiB` eMMC、5.5 寸 ST7703 `720x1280` MIPI DSI 屏）的 **OpenHarmony 6.1.1 LTS**（API 23，Linux `6.6.101`）可复现 `repo` 清单、纯文本上游补丁集、Android `boot.img` 封装工具与一键构建脚本。

可直接刷写的整包镜像与补丁压缩包托管在 [cdryzun/px30-openharmony-st7703](https://github.com/cdryzun/px30-openharmony-st7703)。

## 硬件实测状态

| 子系统 | 状态 | 实测结果 |
| :--- | :--- | :--- |
| 引导与内核 | 通过 | 原厂 U-Boot `2017.09` 引导 Android `boot.img` v0 进入 Linux `6.6.101`，正常挂载 eMMC（`ff390000.mmc`），串口零 panic、oops 或 spinlock 异常 |
| ST7703 `720x1280` MIPI 屏 | 通过 | 零手工补丁冷启动自动点亮（DTS 禁用 `route_dsi`），通过 `const.product.cpu_render=true` 走 CPU Skia 光栅化正常渲染锁屏、桌面、设置与系统应用 |
| Goodix GT5688 触控（`1-0014`） | 通过 | `720x1280` 坐标 1:1 对齐，上滑解锁与应用切换实测准确 |
| PWM 背光（`pwm1`） | 通过 | 实测支持亮度梯度调节（`50 / 150 / 220`） |
| AP6212A Wi-Fi（`bcmdhd_wifi6`） | 通过 | 补齐 OTP MAC 回退防止随机 MAC 导致 `cur_etheraddr -21` 断网，扫描列出 30+ 个 2.4 GHz 热点，系统设置实测关联真实热点并通过 DHCP 获址与网关 ICMP 连通 |
| AP6212A 蓝牙（`/dev/ttyS1`） | 通过 | `&uart1` 切回 PIO 模式并降速至 `1500000` 波特率，加载 `BCM4343A1.hcd`，读出 OTP MAC，`Bt/Ble` 稳态在线并扫描发现周边真实蓝牙设备 |
| RK809 ALSA 声卡（`card0`） | 通过 | `rockchiprk809` 通过 `audio_host` 注册并打开 `/dev/snd/pcmC0D0p`，实测以 `44.1 kHz S16_LE 2ch` 稳定推流无报错（未在现场人工试听喇叭与耳机口物理出声） |
| `1.9 GiB` 内存与 `1 GiB` ZRAM | 通过 | 洁净冷启动后剩余 `1,241 MB` 内存（ZRAM 占用 `0`），连续切换多应用后剩余 `479~728 MB`，零 OOM、零僵尸进程、零 `faultlogger` 崩溃 |
| USB OTG（`hdc`）、USB Host、UART5 | 通过 | `ff300000.usb` HDC 调试稳定，EHCI/OHCI 控制器与 `/dev/ttyS5` 节点在线 |
| 时区与时钟 | 通过 | 预置 `Asia/Shanghai` 上海时区、24 小时制及国内 NTP 服务器组 |

### 已知硬件与架构边界

- **Mali-G31 GPU（`0x07000903`）**：缺少适配 PX30 Bifrost G31 的 OpenHarmony musl `libmali` 闭源库，且 OpenHarmony 6.1 LTS 内置 Mesa `25.0.1` 的 `platform_ohos.c` 不含 Panfrost KMS/DRM 后端。本版本采用运行时 CPU Skia 光栅化（`const.product.cpu_render=true`）承载全部界面渲染。
- **TF 卡槽（`sdmmc`）**：与 UART2 调试串口（`ttyFIQ0`，`1500000` 波特率）共用 `gpio1-26` 引脚，设备树显式禁用 `sdmmc` 以保留完整串口日志，系统全部运行于板载 `14.6 GiB` eMMC。
- **MIPI 摄像头（OV5695）与 RJ45 有线网口（RMII `eth0`）**：当前测试底板存在已知硬件/拨码问题，本轮仅留存探测基线，不纳入通过项。
- **VPU / RGA2**：Linux 6.6 下 `rga_iommu_bind` 未就绪，本版本未启用 `/dev/rga` 与 `/dev/mpp_service`。

## 目录结构

- `default.xml`、`ohos/`、`chipsets/`：锁定全部 507 个子仓的 `repo` 清单（498 个官方 `OpenHarmony-v6.1.1-LTS` 上游仓 + 9 个精确提交 SHA 锁定的 PX30 适配仓）。
- `patches/`：针对官方 `OpenHarmony-v6.1.1-LTS` 的 7 份纯文本统一 diff 补丁（均已通过 `git apply --check`）。
- `packaging/`：实机验证通过的 `parameter.txt`、`package-file` 与可字节级复现 `boot.img` 的 `mkbootimg_px30.py`。
- `scripts/build_px30_ohos61.sh`：一键同步、拉取预编译工具链、全量/增量编译、整包封装与构建溯源脚本。
- `PROVENANCE.md`：全部 9 个适配仓的基线/目标提交 SHA、内核版本及产物字节数与 SHA-256 账本。

## 一键构建与复现

在 Ubuntu 22.04 x86_64 宿主机或编译容器内准备好 `repo`、`git`、`git-lfs`、`python3`、`ccache`、OpenHarmony 6.1 标准编译依赖以及 Rockchip `afptool` / `rkImageMaker` 后执行：

```bash
git clone https://github.com/cdryzun/px30-ohos61-manifest.git
cd px30-ohos61-manifest

# 1. 校验清单 XML、补丁洁净度与脚本语法
./scripts/build_px30_ohos61.sh --mode verify

# 2. 预演完整构建流程（不改动磁盘）
./scripts/build_px30_ohos61.sh --mode full --workspace /path/to/px30-ohos61-sdk --dry-run

# 3. 执行端到端同步、预编译下载、全量构建与 update.img 整包封装
./scripts/build_px30_ohos61.sh --mode full --workspace /path/to/px30-ohos61-sdk --rockdev-tools /path/to/rockdev/tools --jobs "$(nproc)"
```

本地修改内核或用户态后执行增量重编与重新打包：

```bash
./scripts/build_px30_ohos61.sh --mode fast-rebuild --workspace /path/to/px30-ohos61-sdk
./scripts/build_px30_ohos61.sh --mode pack --workspace /path/to/px30-ohos61-sdk --rockdev-tools /path/to/rockdev/tools
```

每次执行 `--mode pack` 都会在输出目录同步生成 `SHA256SUMS.txt` 与 `build_provenance.json`（记录 manifest 提交 SHA、全部 9 个 PX30 子仓当前提交 SHA、`boot.img` 与 `update.img` 精确字节数及 SHA-256），用于完整构建回溯。

## 许可证

本仓库新增脚本、打包工具与清单配置遵循 Apache-2.0；OpenHarmony 上游组件与 Linux 内核代码遵循各自原仓库许可证。
