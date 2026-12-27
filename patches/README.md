# Upstream Patch Set (OpenHarmony-v6.1.1-LTS)

Every file in this directory is a pure-text unified diff generated directly from the corresponding pinned repository in `default.xml`. If you use `repo init` with `px30-ohos61-manifest`, all patches are already included via the pinned GitHub repositories. Keep these patches if you want to audit individual changes or apply them manually onto a stock `OpenHarmony-v6.1.1-LTS` checkout.

| Patch File | Target Path | Upstream Base SHA | Summary |
| :--- | :--- | :--- | :--- |
| `01_build.patch` | `build` | `d09bc080c463724bbe7b2fcf207b69a6af05f519` | Add `px30_evb` entries to GN compilation allowlists |
| `02_base_startup_init.patch` | `base/startup/init` | `a30a0156a0412e7d2d57e24ed6cb0a92c7232e43` | Bind-mount `/system/etc/audio` into chipset sandbox for ALSA `audio_host` |
| `03_device_soc_rockchip.patch` | `device/soc/rockchip` | `8131a114efad237b228d89f8acea729eec8344c6` | Enable DRM software composition fallback when RGA/GPU is absent on PX30 |
| `04_foundation_communication_wifi.patch` | `foundation/communication/wifi` | `04047cae0024016ed53c550ce2ca7d016230f15f` | Fix `HdiBssGetVendorBeacon` out-of-bounds read on `scanResult->beaconIe` |
| `05_foundation_graphic_graphic_2d.patch` | `foundation/graphic/graphic_2d` | `bffb66fba79192e0b41973778519f90088ac8c4a` | Add runtime `const.product.cpu_render` CPU Skia rasterization mode |
| `06_third_party_libjpeg_turbo.patch` | `third_party/libjpeg-turbo` | `5b3734acd569a140d1876dadfa56862453cbdd62` | Add `px30_evb` camera pipeline visibility |
| `07_kernel_linux_config_px30_evb.patch` | `kernel/linux/config` | `b3b90d695566917e19834ff47766d1de6c01c6b4` | Add Linux `6.6.101` `arm64_defconfig` for Rockchip PX30 MINI EVB |

## Manual Apply Check

```bash
git -C build apply --check /path/to/patches/01_build.patch
git -C base/startup/init apply --check /path/to/patches/02_base_startup_init.patch
git -C device/soc/rockchip apply --check /path/to/patches/03_device_soc_rockchip.patch
git -C foundation/communication/wifi apply --check /path/to/patches/04_foundation_communication_wifi.patch
git -C foundation/graphic/graphic_2d apply --check /path/to/patches/05_foundation_graphic_graphic_2d.patch
git -C third_party/libjpeg-turbo apply --check /path/to/patches/06_third_party_libjpeg_turbo.patch
git -C kernel/linux/config apply --check /path/to/patches/07_kernel_linux_config_px30_evb.patch
```
