#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
MANIFEST_URL="${MANIFEST_URL:-https://github.com/cdryzun/px30-ohos61-manifest.git}"
MANIFEST_BRANCH="${MANIFEST_BRANCH:-refs/tags/v6.1.1-lts-r3}"

WORKSPACE="${PWD}/px30-ohos61-workspace"
OUTPUT_DIR=""
ROCKDEV_TOOLS="${ROCKDEV_TOOLS:-}"
MODE="full"
JOBS="$(nproc)"
DRY_RUN=0

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

One-click reproducible sync, build, pack, and provenance script for
Rockchip PX30 MINI EVB OpenHarmony 6.1.1 LTS (API 23, Linux 6.6.101).

Options:
  --mode <mode>          full | sync | prebuilts | build | fast-rebuild | pack | preflight | verify (default: full)
  --workspace <dir>      OpenHarmony SDK workspace path (default: ./px30-ohos61-workspace)
  --output-dir <dir>     Output directory for update.img and provenance (default: <workspace>/out/px30_release)
  --rockdev-tools <dir>  Directory containing Rockchip afptool and rkImageMaker (or found in PATH)
  --dry-run              Print planned commands without modifying files
  -h, --help             Show this help message
EOF
}

log() {
  printf "[%s] %s\n" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

die() {
  printf "ERROR: %s\n" "$*" >&2
  exit 1
}

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf "[dry-run] %s\n" "$*"
    return 0
  fi
  "$@"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode) MODE="${2:-}"; shift 2 ;;
    --workspace) WORKSPACE="${2:-}"; shift 2 ;;
    --output-dir) OUTPUT_DIR="${2:-}"; shift 2 ;;
    --rockdev-tools) ROCKDEV_TOOLS="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown option: $1" ;;
  esac
done

case "$MODE" in
  full|sync|prebuilts|build|fast-rebuild|pack|preflight|verify) ;;
  *) die "Unsupported --mode: $MODE" ;;
esac

[[ -n "$WORKSPACE" ]] || die "Workspace path is empty"
if [[ -z "$OUTPUT_DIR" ]]; then
  OUTPUT_DIR="${WORKSPACE}/out/px30_release"
fi

do_sync() {
  log "Syncing OpenHarmony 6.1.1 LTS + PX30 pinned manifest into ${WORKSPACE}"
  run_cmd mkdir -p "$WORKSPACE"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf "[dry-run] (cd %q && repo init -u %q -b %q -m default.xml)\n" "$WORKSPACE" "$MANIFEST_URL" "$MANIFEST_BRANCH"
    printf "[dry-run] (cd %q && repo sync -c -j%q --no-tags)\n" "$WORKSPACE" "$JOBS"
    printf "[dry-run] (cd %q && repo forall -e -c \"git lfs pull\")\n" "$WORKSPACE"
    return 0
  fi
  command -v git-lfs >/dev/null || die "Install Git LFS before syncing"
  command -v repo >/dev/null 2>&1 || die "repo tool not found in PATH"
  (
    cd "$WORKSPACE"
    repo init -u "$MANIFEST_URL" -b "$MANIFEST_BRANCH" -m default.xml
    repo sync -c -j"$JOBS" --no-tags
    repo forall -e -c "git lfs pull"
  )
}

do_prebuilts() {
  log "Running OpenHarmony prebuilts_download.sh in ${WORKSPACE}"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf "[dry-run] (cd %q && bash build/prebuilts_download.sh)\n" "$WORKSPACE"
    return 0
  fi
  [[ -f "$WORKSPACE/build/prebuilts_download.sh" ]] || die "Missing $WORKSPACE/build/prebuilts_download.sh (run --mode sync first)"
  (cd "$WORKSPACE" && bash build/prebuilts_download.sh)
}

do_preflight() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '%s\n' '[dry-run] Check meson>=1.1.0, mako and PyYAML with the host Python'
    return
  fi
  local meson_bin=meson
  if [[ -f /usr/local/bin/meson ]]; then
    meson_bin=/usr/local/bin/meson
  fi
  local version
  version="$("$meson_bin" --version)" || die "Install meson>=1.1.0"
  python3 -B - "$version" <<'PYTHON'
import re
import sys

version = sys.argv[1]
if not re.fullmatch(r"[0-9]+[.][0-9]+[.][0-9]+", version) or tuple(map(int, version.split('.'))) < (1, 1, 0):
    sys.exit(f"Expected meson>=1.1.0, found {version}")
try:
    import mako
    import yaml
except ImportError as exc:
    sys.exit(f"Install mako and PyYAML for {sys.executable}: {exc}")
print(f"Meson {version}, Mako {mako.__version__}, PyYAML {yaml.__version__}")
PYTHON
}

do_build() {
  local fast_flag="${1:-0}"
  local extra=()
  if [[ "$fast_flag" -eq 1 ]]; then
    extra+=(--fast-rebuild)
  fi
  log "Building product px30_evb (target_cpu=arm, kernel=linux-6.6.101)"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf "[dry-run] (cd %q && ./build.sh --product-name px30_evb --ccache %s)\n" "$WORKSPACE" "${extra[*]:-}"
    return 0
  fi
  [[ -x "$WORKSPACE/build.sh" ]] || die "Missing $WORKSPACE/build.sh"
  (cd "$WORKSPACE" && ./build.sh --product-name px30_evb --ccache "${extra[@]}")
}

resolve_rockdev_tool() {
  local name="$1"
  if [[ -n "$ROCKDEV_TOOLS" && -x "$ROCKDEV_TOOLS/$name" ]]; then
    printf "%s\n" "$ROCKDEV_TOOLS/$name"
    return 0
  fi
  if command -v "$name" >/dev/null 2>&1; then
    command -v "$name"
    return 0
  fi
  return 1
}

do_pack() {
  log "Packing Android boot.img (v0) and Rockchip standalone PX30-OHOS6.1LTS-panfrost-r3-update.img"
  local img_dir="${WORKSPACE}/out/px30_evb/packages/phone/images"
  local k_dir="${WORKSPACE}/out/kernel/OBJ/linux-6.6"
  local loader_dir="${WORKSPACE}/device/board/rockchip/px30_evb/loader"
  local pack_dir="${OUTPUT_DIR}/pack_stage"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf "[dry-run] python3 %q --kernel %q --ramdisk %q --second %q --output %q\n" "$MANIFEST_DIR/packaging/mkbootimg_px30.py" "$k_dir/arch/arm64/boot/Image" "$img_dir/ramdisk.img" "$k_dir/resource.img" "$pack_dir/Image/boot.img"
    printf "[dry-run] afptool -pack %q %q\n" "$pack_dir" "$OUTPUT_DIR/firmware.img"
    printf "[dry-run] rkImageMaker -RKPX30 %q %q %q -os_type:androidos\n" "$pack_dir/Image/MiniLoaderAll.bin" "$OUTPUT_DIR/firmware.img" "$OUTPUT_DIR/PX30-OHOS6.1LTS-panfrost-r3-update.img"
    printf "[dry-run] write %q and %q\n" "$OUTPUT_DIR/SHA256SUMS.txt" "$OUTPUT_DIR/build_provenance.json"
    return 0
  fi

  local afptool rkimg
  afptool="$(resolve_rockdev_tool afptool)" || die "afptool not found; pass --rockdev-tools <dir> or add to PATH"
  rkimg="$(resolve_rockdev_tool rkImageMaker)" || die "rkImageMaker not found; pass --rockdev-tools <dir> or add to PATH"

  for req in "$k_dir/arch/arm64/boot/Image" "$k_dir/resource.img" "$img_dir/ramdisk.img" "$img_dir/updater.img" "$img_dir/sys_prod.img" "$img_dir/chip_prod.img" "$img_dir/system.img" "$img_dir/vendor.img" "$img_dir/userdata.img" "$loader_dir/MiniLoaderAll.bin" "$loader_dir/uboot.img" "$loader_dir/trust.img"; do
    [[ -f "$req" ]] || die "Required build artifact missing: $req"
  done

  for name in pack_stage firmware.img boot_panfrost_r3.img PX30-OHOS6.1LTS-panfrost-r3-update.img SHA256SUMS.txt build_provenance.json; do
    [[ ! -e "$OUTPUT_DIR/$name" && ! -L "$OUTPUT_DIR/$name" ]] || die "Choose a new --output-dir to keep $name"
  done
  mkdir -p "$OUTPUT_DIR"
  mkdir "$pack_dir" "$pack_dir/Image"

  cp "$MANIFEST_DIR/packaging/package-file" "$pack_dir/package-file"
  cp "$MANIFEST_DIR/packaging/parameter.txt" "$pack_dir/Image/parameter.txt"
  cp "$loader_dir/MiniLoaderAll.bin" "$pack_dir/Image/MiniLoaderAll.bin"
  cp "$loader_dir/uboot.img" "$pack_dir/Image/uboot.img"
  cp "$loader_dir/trust.img" "$pack_dir/Image/trust.img"
  dd if=/dev/zero of="$pack_dir/Image/misc.img" bs=1024 count=64 status=none

  python3 "$MANIFEST_DIR/packaging/mkbootimg_px30.py" --kernel "$k_dir/arch/arm64/boot/Image" --ramdisk "$img_dir/ramdisk.img" --second "$k_dir/resource.img" --output "$pack_dir/Image/boot.img"

  for part in updater.img sys_prod.img chip_prod.img system.img vendor.img userdata.img; do
    cp "$img_dir/$part" "$pack_dir/Image/$part"
  done

  "$afptool" -pack "$pack_dir" "$OUTPUT_DIR/firmware.img"
  "$rkimg" -RKPX30 "$pack_dir/Image/MiniLoaderAll.bin" "$OUTPUT_DIR/firmware.img" "$OUTPUT_DIR/PX30-OHOS6.1LTS-panfrost-r3-update.img" -os_type:androidos
  rm -f "$OUTPUT_DIR/firmware.img"

  (
    cd "$OUTPUT_DIR"
    cp pack_stage/Image/boot.img boot_panfrost_r3.img
    sha256sum boot_panfrost_r3.img PX30-OHOS6.1LTS-panfrost-r3-update.img > SHA256SUMS.txt
  )
  write_provenance "$OUTPUT_DIR/boot_panfrost_r3.img" "$OUTPUT_DIR/PX30-OHOS6.1LTS-panfrost-r3-update.img"
  log "Packaging complete: $OUTPUT_DIR/PX30-OHOS6.1LTS-panfrost-r3-update.img"
}

write_provenance() {
  local boot_img="$1"
  local update_img="$2"
  python3 - "$MANIFEST_DIR" "$WORKSPACE" "$boot_img" "$update_img" "$OUTPUT_DIR/build_provenance.json" << "PY"
import datetime, hashlib, json, pathlib, subprocess, sys

man_dir, ws_dir, boot_p, upd_p, out_p = [pathlib.Path(x) for x in sys.argv[1:6]]

def git_rev(path):
    r = subprocess.run(["git", "-C", str(path), "rev-parse", "HEAD"], capture_output=True, text=True)
    r.check_returncode()
    return r.stdout.strip()

def sha256_file(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

tracked = [
    "build",
    "base/startup/init",
    "device/soc/rockchip",
    "device/board/rockchip",
    "vendor/rockchip",
    "foundation/communication/wifi",
    "foundation/graphic/graphic_2d",
    "third_party/libjpeg-turbo",
    "third_party/mesa3d",
    "kernel/linux/config",
]
repos = {p: git_rev(ws_dir / p) for p in tracked}
doc = {
    "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "product": "px30_evb",
    "openharmony_base": "OpenHarmony-v6.1.1-LTS",
    "kernel_version": "6.6.101",
    "manifest_commit": git_rev(man_dir),
    "repositories": repos,
    "artifacts": {
        "boot_panfrost_r3.img": {"bytes": boot_p.stat().st_size, "sha256": sha256_file(boot_p)},
        "PX30-OHOS6.1LTS-panfrost-r3-update.img": {"bytes": upd_p.stat().st_size, "sha256": sha256_file(upd_p)},
    },
}
out_p.write_text(json.dumps(doc, indent=2) + "\n")
print(f"Wrote build provenance: {out_p}")
PY
}

do_verify() {
  log "Verifying manifest XML integrity, patch hygiene, and script syntax"
  bash -n "$0"
  python3 - "$MANIFEST_DIR" << "PY"
import pathlib, xml.etree.ElementTree as ET, sys

man = pathlib.Path(sys.argv[1])
seen = {}
pins = {}
def walk(rel):
    r = ET.fromstring((man / rel).read_text())
    for inc in r.findall("include"):
        walk(inc.attrib["name"])
    for proj in r.findall("project"):
        path = proj.attrib.get("path", proj.attrib["name"])
        if path in seen:
            sys.exit(f"Duplicate project path: {path}")
        seen[path] = rel
        if proj.get("remote") == "github":
            sha = proj.get("revision", "")
            if len(sha) != 40 or any(c not in "0123456789abcdef" for c in sha):
                sys.exit(f"Invalid commit for {path}")
            pins[path] = sha
walk("default.xml")
patches = sorted((man / "patches").glob("*.patch"))
if len(pins) != 10 or "third_party/mesa3d" not in pins:
    sys.exit("Expected ten PX30 pins including Mesa")
if len(patches) != 8:
    sys.exit(f"Expected eight patches, found {len(patches)}")
for pf in patches:
    raw = pf.read_bytes()
    raw.decode("utf-8")
    if not raw.startswith(b"diff --git ") or any(mark in raw for mark in (b"Binary files ", b"GIT binary patch", b"\0")):
        sys.exit(f"Invalid text patch: {pf.name}")
print(f"VERIFY PASS: {len(seen)} unique projects in default.xml, {len(patches)} clean pure-text patches.")
PY
}

case "$MODE" in
  sync) do_sync ;;
  prebuilts) do_prebuilts ;;
  preflight) do_preflight ;;
  build) do_preflight; do_build 0 ;;
  fast-rebuild) do_preflight; do_build 1 ;;
  pack) do_pack ;;
  verify) do_verify ;;
  full)
    do_preflight
    do_sync
    do_prebuilts
    do_build 0
    do_pack
    ;;
esac
