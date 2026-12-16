"""按 edge-tts 网站 favicon.svg 的视觉生成 Windows ICO 与 Android launcher 图标。

用法:
    python scripts/build_app_icon.py
    python scripts/build_app_icon.py --windows-only
    python scripts/build_app_icon.py --android-only

说明:
    直接按 favicon.svg 的渐变色、圆角矩形与三条音频柱用 Pillow 重绘,
    不依赖 cairosvg / 系统 cairo DLL。
"""

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUT = ROOT / "windows" / "runner" / "resources" / "app_icon.ico"
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
SIZES = [(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
ANDROID_SIZES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

C0 = (0xA5, 0xB4, 0xFC)
C1 = (0xC4, 0xB5, 0xFD)
C2 = (0xF9, 0xA8, 0xD4)
SUPER_SAMPLE = 1024


def _lerp_color(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def _gradient(size: int) -> Image.Image:
    image = Image.new("RGBA", (size, size))
    pixels = image.load()
    max_sum = 2 * (size - 1)
    for y in range(size):
        for x in range(size):
            t = (x + y) / max_sum
            color = _lerp_color(C0, C1, t * 2) if t <= 0.5 else _lerp_color(C1, C2, (t - 0.5) * 2)
            pixels[x, y] = (*color, 255)
    return image


def build_icon() -> Image.Image:
    size = SUPER_SAMPLE
    scale = size / 64.0

    image = _gradient(size)

    # 圆角矩形透明蒙版(对应 SVG: x=4 y=4 w=56 h=56 rx=15)
    mask = Image.new("L", (size, size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle(
        (4 * scale, 4 * scale, 60 * scale, 60 * scale),
        radius=15 * scale,
        fill=255,
    )
    image.putalpha(mask)

    # 三条白色音频柱(对应 SVG 中的三个 rect)
    draw = ImageDraw.Draw(image)
    for x, y, h in ((19, 25, 14), (28, 16, 32), (37, 22, 20)):
        draw.rounded_rectangle(
            (x * scale, y * scale, (x + 6) * scale, (y + h) * scale),
            radius=3 * scale,
            fill=(255, 255, 255, 255),
        )

    return image.resize((512, 512), Image.Resampling.LANCZOS)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    parser.add_argument("--windows-only", action="store_true")
    parser.add_argument("--android-only", action="store_true")
    args = parser.parse_args()

    icon = build_icon()

    if not args.android_only:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        icon.save(args.out, format="ICO", sizes=SIZES)
        with Image.open(args.out) as saved:
            sizes = sorted(saved.ico.sizes())
        print(f"Wrote {args.out} ({args.out.stat().st_size} bytes), sizes: {sizes}")

    if not args.windows_only:
        for folder, size in ANDROID_SIZES.items():
            destination = ANDROID_RES / folder / "ic_launcher.png"
            destination.parent.mkdir(parents=True, exist_ok=True)
            icon.resize((size, size), Image.Resampling.LANCZOS).save(
                destination, format="PNG"
            )
            print(f"Wrote {destination} ({size}x{size})")


if __name__ == "__main__":
    main()
