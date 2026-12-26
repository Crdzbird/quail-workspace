#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Builds quail's logo, icons and README banner from the shapes below.

Usage: brand/build.py   (needs Google Chrome, the Dart SDK, Pillow and
fontTools; run quail_gallery/tool/looks_test.dart first for looks.png)

The mark is a QR finder eye, a 7 by 7 ring around a 3 by 3 ball, with a
quail's plume and beak. The bird on the banner is a real code drawn by
quail (quail/tool/brand_bird.dart) that opens the package on pub.dev.
"""

import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
BRAND = ROOT / "brand"
CHROME = os.environ.get(
    "CHROME_PATH",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
)
INK, RUST, CREAM, AMBER = "#22303C", "#C4572A", "#F7EFE2", "#F08A4B"
LINK = "https://pub.dev/packages/quail"
K = 0.5523


def box(x, y, w, h, tl, tr, br, bl):
    """A rectangle with its own radius at each corner."""
    r, b = x + w, y + h
    q = 1 - K
    return (
        f"M{x + tl:g} {y:g}H{r - tr:g}"
        f"C{r - tr * q:g} {y:g} {r:g} {y + tr * q:g} {r:g} {y + tr:g}"
        f"V{b - br:g}C{r:g} {b - br * q:g} {r - br * q:g} {b:g} {r - br:g} {b:g}"
        f"H{x + bl:g}C{x + bl * q:g} {b:g} {x:g} {b - bl * q:g} {x:g} {b - bl:g}"
        f"V{y + tl:g}C{x:g} {y + tl * q:g} {x + tl * q:g} {y:g} {x + tl:g} {y:g}Z"
    )


PLUME = (
    "M212 190C200 112 240 42 318 42C364 42 398 70 398 108"
    "A39 39 0 0 1 320 108C320 92 310 85 296 87C264 92 250 134 254 190Z"
)
BEAK = "M372 264C414 270 450 294 464 326C438 334 406 340 372 340Z"


def mark(main, accent):
    """The logo on a 512 canvas: plume and beak behind the finder eye."""
    ring = box(84, 176, 294, 294, 104, 104, 104, 0)
    hole = box(126, 218, 210, 210, 64, 64, 64, 8)
    ball = box(168, 260, 126, 126, 42, 42, 42, 42)
    return (
        f'<path fill="{accent}" d="{PLUME}{BEAK}"/>'
        f'<path fill="{main}" fill-rule="evenodd" d="{ring}{hole}{ball}"/>'
    )


def wordmark(main, accent):
    """The name in bowls cut like the mark; 20 units per stroke, baseline 0."""
    s, n, r = 21, 100, 46

    def bowl(x):
        o = box(x, -n, n, n, r, 0, 0, r)
        i = box(x + s, s - n, n - 2 * s, n - 2 * s, r - s, 6, 6, r - s)
        return o + i

    def stem(x, top, bottom):
        return f"M{x} {top}H{x + s}V{bottom}H{x}Z"

    q = bowl(0) + stem(n - s, 0, 40)
    u = (
        f"M124 {-n}H{124 + s}V{-r}C{124 + s} -30 {124 + r - 9} {-s} {124 + r} {-s}"
        f"H{224 - s}V{-n}H224V0H{124 + r}C{124 + r * (1 - K):g} 0 124"
        f" {-r * (1 - K):g} 124 {-r}Z"
    )
    a = bowl(248)
    i = stem(372, -n, 0)
    l = stem(417, -146, 0)
    dot = box(370, -146, 25, 25, 8, 8, 8, 8)
    return (
        f'<path fill="{main}" fill-rule="evenodd" d="{q}{u}{a}{i}{l}"/>'
        f'<path fill="{accent}" d="{dot}"/>'
    )


BIRD = [
    ((0, 372), (92, 356), (116, 296), (122, 214)),
    ((122, 214), (130, 92), (214, 20), (332, 20)),
    ((332, 20), (446, 20), (504, 100), (504, 196)),
    ((504, 196), (504, 240), (520, 280), (514, 340)),
    ((514, 340), (502, 462), (418, 528), (300, 528)),
    ((300, 528), (170, 528), (60, 470), (0, 372)),
]


def outline():
    """The bird's body as points along its curves."""
    points = []
    for p0, p1, p2, p3 in BIRD:
        for k in range(40):
            t = k / 40
            c = ((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t**3)
            points.append(
                [sum(c[j] * (p0, p1, p2, p3)[j][a] for j in range(4)) for a in (0, 1)]
            )
    return points


def bird_code(work):
    """The body as quail draws it: its SVG and where the code sits."""
    points = work / "outline.json"
    points.write_text(json.dumps(outline()))
    out = work / "bird.svg"
    run = subprocess.run(
        ["dart", "run", "tool/brand_bird.dart", str(points), LINK, str(out)],
        cwd=ROOT / "quail", check=True, capture_output=True, text=True,
    )
    return out.read_text(), json.loads(run.stdout.strip().splitlines()[-1])


def svg(w, h, body, title, box_=None):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
        f'viewBox="{box_ or f"0 0 {w} {h}"}" role="img" aria-label="{title}">'
        f"<title>{title}</title>{body}</svg>\n"
    )


def render(source, target, w, h, work):
    """Renders an SVG file to a PNG of w by h pixels."""
    page = work / "page.html"
    page.write_text(
        "<style>html,body{margin:0}img{display:block}</style>"
        f'<img src="{source.as_uri()}" width="{w}" height="{h}">'
    )
    subprocess.run(
        [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
         "--allow-file-access-from-files", "--default-background-color=00000000",
         f"--user-data-dir={work / 'chrome'}", f"--window-size={max(w, 500)},{max(h, 500)}",
         f"--screenshot={work / 'shot.png'}", page.as_uri()],
        check=True, capture_output=True,
    )
    from PIL import Image

    Image.open(work / "shot.png").crop((0, 0, w, h)).save(target, optimize=True)


def text(x, y, size, words, color, weight=400):
    """Words in Roboto as outlines, so the SVG needs no font."""
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont

    name = "Medium" if weight > 400 else "Regular"
    font = TTFont(ROOT / f"quail_extension/fonts/Roboto-{name}.ttf")
    glyphs, names = font.getGlyphSet(), font.getBestCmap()
    k, pen = size / font["head"].unitsPerEm, SVGPathPen(glyphs, lambda v: f"{v:.1f}")
    for ch in words:
        glyph = glyphs[names[ord(ch)]]
        glyph.draw(TransformPen(pen, (k, 0, 0, -k, x, y)))
        x += glyph.width * k
    return f'<path fill="{color}" d="{pen.getCommands()}"/>'


def banner(work):
    """1600 by 600: the name on the left, the bird on the right."""
    code, at = bird_code(work)
    inner = re.search(r"<svg[^>]*viewBox=\"([^\"]+)\"[^>]*>(.*)</svg>", code, re.S)
    high = 420
    k = high / at["height"]
    wide = at["width"] * k
    x, y = 1530 - 70 - wide, 600 - 52 - high
    f = high / 508
    head = (
        f'<g transform="translate({x:g} {y - 20 * f:g}) scale({f:g})">'
        f'<path fill="{RUST}" d="M300 40C286 -32 318 -92 392 -92'
        "C436 -92 466 -66 466 -30A37 37 0 0 1 392 -30C392 -46 382 -52 370 -50"
        'C342 -46 334 -10 340 40Z"/>'
        f'<path fill="{RUST}" d="M496 128C540 134 574 156 588 188C562 196 532 202 496 202Z"/></g>'
    )
    body = (
        f'<rect width="1600" height="600" fill="{CREAM}"/>'
        f'<g transform="translate(104 318) scale(1.62)">{wordmark(INK, RUST)}</g>'
        + text(104, 460, 38, "QR codes for Dart and Flutter,", INK)
        + text(104, 510, 38, "drawn and read by one C++ core.", INK)
        + head
        + f'<svg x="{x:g}" y="{y:g}" width="{wide:g}" height="{high}" '
        f'viewBox="{inner[1]}">{inner[2]}</svg>'
    )
    return svg(1600, 600, body, "quail: QR codes for Dart and Flutter")


def app_icons(work):
    """Every size the gallery and the extension need, from two masters."""
    from PIL import Image

    full = work / "full.svg"
    place = '<g transform="translate(57 58) scale(.76)">'
    square = f'<rect width="512" height="512" fill="{CREAM}"/>'
    full.write_text(svg(512, 512, f"{square}{place}{mark(INK, RUST)}</g>", "quail"))
    render(full, work / "full.png", 1024, 1024, work)
    render(BRAND / "icon.svg", work / "round.png", 1024, 1024, work)
    fill = Image.open(work / "full.png").convert("RGB")
    tile = Image.open(work / "round.png").convert("RGBA")
    mac = Image.new("RGBA", (1024, 1024))
    mac.paste(tile.resize((824, 824), Image.LANCZOS), (100, 100))
    gallery = ROOT / "quail_gallery"
    web = gallery / "web/icons"
    for master, paths in (
        (fill, [*gallery.glob("ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png"),
                *web.glob("*.png")]),
        (mac, gallery.glob("macos/Runner/Assets.xcassets/AppIcon.appiconset/*.png")),
        (tile, [*gallery.glob("android/app/src/main/res/mipmap-*/ic_launcher.png"),
                *(ROOT / "quail_extension/web/icons").glob("*.png"),
                gallery / "web/favicon.png", gallery / "assets/logo.png"]),
    ):
        for path in paths:
            size = Image.open(path).size
            master.resize(size, Image.LANCZOS).save(path, optimize=True)
    tile.save(gallery / "windows/runner/resources/app_icon.ico",
              sizes=[(n, n) for n in (16, 32, 48, 64, 128, 256)])


def main():
    with tempfile.TemporaryDirectory() as tmp:
        work = pathlib.Path(tmp)
        tile = f'<rect width="512" height="512" rx="112" fill="{CREAM}"/>'
        inset = f'<g transform="translate(34 38) scale(.84)">{mark(INK, RUST)}</g>'
        files = {
            "logo.svg": svg(512, 512, mark(INK, RUST), "quail"),
            "logo-dark.svg": svg(512, 512, mark(CREAM, AMBER), "quail"),
            "icon.svg": svg(512, 512, tile + inset, "quail"),
            "banner.svg": banner(work),
        }
        for name, content in files.items():
            (BRAND / name).write_text(content)
        render(BRAND / "logo.svg", BRAND / "logo.png", 512, 512, work)
        render(BRAND / "icon.svg", BRAND / "icon.png", 512, 512, work)
        render(BRAND / "banner.svg", BRAND / "banner.png", 1600, 600, work)
        app_icons(work)
        for source, target in (
            ("icon.png", "quail/doc/icon.png"),
            ("banner.png", "quail/doc/banner.png"),
            ("looks.png", "quail_flutter/doc/looks.png"),
            ("logo.png", "quail_gallery/assets/mark.png"),
        ):
            (ROOT / target).parent.mkdir(exist_ok=True)
            shutil.copyfile(BRAND / source, ROOT / target)


if __name__ == "__main__":
    sys.exit(main())
