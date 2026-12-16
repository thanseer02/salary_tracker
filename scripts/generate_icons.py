#!/usr/bin/env python3
"""Generates 1024x1024 app_icon.png and app_icon_foreground.png using pure Python."""
import os
import struct
import zlib

SIZE = 1024


def write_png(path: str, pixels: bytearray) -> None:
    def chunk(tag: bytes, data: bytes) -> bytes:
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    raw = bytearray()
    stride = SIZE * 4
    for y in range(SIZE):
        raw.append(0)
        raw.extend(pixels[y * stride : (y + 1) * stride])

    ihdr = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(bytes(raw), 6))
        + chunk(b"IEND", b"")
    )
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)


def dist_to_segment(px: float, py: float, x1: float, y1: float, x2: float, y2: float) -> float:
    dx, dy = x2 - x1, y2 - y1
    if dx == 0 and dy == 0:
        return ((px - x1) ** 2 + (py - y1) ** 2) ** 0.5
    t = max(0.0, min(1.0, ((px - x1) * dx + (py - y1) * dy) / (dx * dx + dy * dy)))
    proj_x, proj_y = x1 + t * dx, y1 + t * dy
    return ((px - proj_x) ** 2 + (py - proj_y) ** 2) ** 0.5


def is_glyph(x: int, y: int) -> bool:
    # Rounded wallet outline: x in [256..768], y in [380..740], stroke ~38
    in_outer = 256 <= x <= 768 and 380 <= y <= 740
    in_inner = 296 <= x <= 728 and 420 <= y <= 700
    if in_outer and not in_inner:
        return True
    # Upward arrow stem + head
    if dist_to_segment(x, y, 512, 230, 512, 540) <= 22:
        return True
    if dist_to_segment(x, y, 420, 322, 512, 230) <= 22:
        return True
    if dist_to_segment(x, y, 604, 322, 512, 230) <= 22:
        return True
    # Wallet clasp circle
    if ((x - 660) ** 2 + (y - 560) ** 2) ** 0.5 <= 32:
        return True
    return False


def generate() -> None:
    full = bytearray(SIZE * SIZE * 4)
    fg = bytearray(SIZE * SIZE * 4)

    for y in range(SIZE):
        for x in range(SIZE):
            idx = (y * SIZE + x) * 4
            t = (x + y) / (2 * SIZE)
            r = int(15 + (20 - 15) * t)
            g = int(118 + (184 - 118) * t)
            b = int(110 + (166 - 110) * t)

            if is_glyph(x, y):
                full[idx : idx + 4] = bytes([255, 255, 255, 255])
                fg[idx : idx + 4] = bytes([255, 255, 255, 255])
            else:
                full[idx : idx + 4] = bytes([r, g, b, 255])
                fg[idx : idx + 4] = bytes([0, 0, 0, 0])

    write_png("assets/icon/app_icon.png", full)
    write_png("assets/icon/app_icon_foreground.png", fg)
    print("Generated assets/icon/app_icon.png and assets/icon/app_icon_foreground.png")


if __name__ == "__main__":
    generate()
