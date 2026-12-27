#!/usr/bin/env python3
"""Build Android boot.img (header v0) compatible with Rockchip PX30 U-Boot 2017.09."""
import argparse
import hashlib
import pathlib
import struct


def pad_to(data: bytes, page_size: int) -> bytes:
    rem = len(data) % page_size
    return data if rem == 0 else data + b"\x00" * (page_size - rem)


def main() -> None:
    ap = argparse.ArgumentParser(description="Pack PX30 Android boot.img v0 (kernel + ramdisk + resource.img)")
    ap.add_argument("--kernel", required=True, type=pathlib.Path)
    ap.add_argument("--ramdisk", required=True, type=pathlib.Path)
    ap.add_argument("--second", required=True, type=pathlib.Path)
    ap.add_argument("--output", required=True, type=pathlib.Path)
    ap.add_argument("--base", type=lambda x: int(x, 0), default=0x10000000)
    ap.add_argument("--kernel-offset", type=lambda x: int(x, 0), default=0x00008000)
    ap.add_argument("--ramdisk-offset", type=lambda x: int(x, 0), default=0x01000000)
    ap.add_argument("--second-offset", type=lambda x: int(x, 0), default=0x00F00000)
    ap.add_argument("--tags-offset", type=lambda x: int(x, 0), default=0x00000100)
    ap.add_argument("--pagesize", type=int, default=2048)
    ap.add_argument("--cmdline", default="")
    ap.add_argument("--board", default="")
    args = ap.parse_args()

    kernel = args.kernel.read_bytes()
    ramdisk = args.ramdisk.read_bytes()
    second = args.second.read_bytes()

    digest = b"\x00" * 32

    board_b = args.board.encode("ascii")[:16].ljust(16, b"\x00")
    cmd_b = args.cmdline.encode("ascii")[:512].ljust(512, b"\x00")
    extra_cmd_b = b"\x00" * 1024

    hdr = struct.pack(
        "<8s10I16s512s32s1024s",
        b"ANDROID!",
        len(kernel), args.base + args.kernel_offset,
        len(ramdisk), args.base + args.ramdisk_offset,
        len(second), args.base + args.second_offset,
        args.base + args.tags_offset,
        args.pagesize,
        0,
        0,
        board_b,
        cmd_b,
        digest,
        extra_cmd_b,
    )
    out = pad_to(hdr, args.pagesize) + pad_to(kernel, args.pagesize) + pad_to(ramdisk, args.pagesize) + pad_to(second, args.pagesize)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(out)
    print(f"Wrote {args.output} ({len(out)} bytes, sha256={hashlib.sha256(out).hexdigest()})")


if __name__ == "__main__":
    main()
