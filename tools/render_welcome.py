"""Render both sizes of the Shan Shui welcome composition as SIXEL."""

import argparse
from itertools import groupby
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


PREVIEW = Path(__file__).resolve().parents[1] / "preview"
WINDOWS_FONTS = Path(os.environ["WINDIR"]) / "Fonts"
USER_FONTS = Path.home() / "AppData/Local/Microsoft/Windows/Fonts"
THEMES = {
    "light": {"background": "#F5F5F5", "ink": "#292B2E", "muted": "#595D63", "red": "#983D37", "gold": "#74501D", "rule": "#CBC4BB"},
    "dark": {"background": "#202124", "ink": "#ECEDEF", "muted": "#C4C8CD", "red": "#EA9B93", "gold": "#F5C783", "rule": "#565156"},
}


def draw_segments(draw, x, y, segments, font):
    for text, color in segments:
        draw.text((x, y), text, fill=color, font=font)
        x += draw.textlength(text, font=font)


def compose(landscape, colors):
    panel = Image.new("RGBA", (1120, 408))
    panel.alpha_composite(landscape, (14, (254 - landscape.height) // 2))
    draw = ImageDraw.Draw(panel)
    cjk_bold = WINDOWS_FONTS / "msyhbd.ttc"
    mono = USER_FONTS / "JetBrainsMonoNerdFontMono-Regular.ttf"
    mono_bold = USER_FONTS / "JetBrainsMonoNerdFontMono-SemiBold.ttf"
    title = ImageFont.truetype(str(cjk_bold), 138)
    heading = ImageFont.truetype(str(mono_bold), 33)
    motto = ImageFont.truetype(str(cjk_bold), 54)
    translation = ImageFont.truetype(str(mono), 16)
    x = 746
    draw.text((x - 9, -5), "山水", fill=colors["red"], font=title)
    draw.text((x, 164), "Shan Shui", fill=colors["ink"], font=heading)
    center = panel.width // 2
    draw.line((center - 42, 268, center + 42, 268), fill=colors["rule"], width=1)
    motto_parts = (
        ("以", colors["ink"]), ("智慧", colors["gold"]), ("创造", colors["ink"]), ("财富", colors["red"]),
    )
    motto_width = sum(draw.textlength(text, font=motto) for text, _ in motto_parts)
    draw_segments(draw, center - motto_width / 2, 285, motto_parts, motto)
    draw.text(
        (center, 365), "Crear riqueza mediante la sabiduría.",
        fill=colors["muted"], font=translation, anchor="mt",
    )
    return panel


def encode_sixel(image, background):
    raster = Image.new("RGBA", image.size, background)
    raster.alpha_composite(image)
    indexed = raster.convert("RGB").quantize(colors=144)
    palette = indexed.getpalette()
    alpha = image.getchannel("A").load()
    pixels = indexed.load()
    registers = []
    for index in range(len(palette) // 3):
        r, g, b = (round(channel * 100 / 255) for channel in palette[index * 3 : index * 3 + 3])
        registers.append(f"#{index};2;{r};{g};{b}")

    bands = []
    for y in range(0, image.height, 6):
        planes = {}
        for offset in range(min(6, image.height - y)):
            for x in range(image.width):
                if alpha[x, y + offset] >= 72:
                    index = pixels[x, y + offset]
                    if index not in planes:
                        planes[index] = [0] * image.width
                    planes[index][x] |= 1 << offset
        encoded = []
        for index, mask in sorted(planes.items()):
            symbols = "".join(chr(63 + dot) for dot in mask).rstrip("?")
            runs = [f"#{index}"]
            for symbol, run in groupby(symbols):
                count = sum(1 for _ in run)
                runs.append(f"!{count}{symbol}" if count > 3 else symbol * count)
            encoded.append("".join(runs))
        bands.append("$".join(encoded))
    header = f'\x1bP0;1;0q"1;1;{image.width};{image.height}'
    return (header + "".join(registers) + "-".join(bands) + "\x1b\\").encode("ascii")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview-dir", type=Path, help="Write color previews here for visual review")
    args = parser.parse_args()
    with Image.open(PREVIEW / "artwork/welcome-landscape.png") as template:
        landscape = template.convert("RGBA")
    landscape.thumbnail((688, 242), Image.Resampling.LANCZOS)

    for mode, colors in THEMES.items():
        panel = compose(landscape, colors)
        compact = panel.resize((728, 265), Image.Resampling.LANCZOS)
        (PREVIEW / f"welcome-{mode}.sixel").write_bytes(encode_sixel(panel, colors["background"]))
        (PREVIEW / f"welcome-{mode}-compact.sixel").write_bytes(encode_sixel(compact, colors["background"]))
        if args.preview_dir:
            args.preview_dir.mkdir(parents=True, exist_ok=True)
            proof = Image.new("RGBA", panel.size, colors["background"])
            proof.alpha_composite(panel)
            proof.convert("RGB").save(args.preview_dir / f"welcome-{mode}.png")


if __name__ == "__main__":
    main()
