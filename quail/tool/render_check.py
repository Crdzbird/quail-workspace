# SPDX-License-Identifier: Apache-2.0
# R7 render comparison: renders the SVG and PDF written by export_samples with
# independent renderers (cairosvg, poppler pdftoppm, optionally headless
# Chrome), compares each render with the core rasterizer at every module
# centre, and decodes each render with OpenCV.
# Usage: python3 -I tool/render_check.py <samples dir> [chrome binary]
import os
import subprocess
import sys
import tempfile

import cairosvg
import cv2
import numpy

root = sys.argv[1]
chrome = sys.argv[2] if len(sys.argv) > 2 else None
detectors = [cv2.QRCodeDetector(), cv2.QRCodeDetectorAruco()]


def load_gray(path):
    image = cv2.imread(path, cv2.IMREAD_UNCHANGED)
    if image.ndim == 3 and image.shape[2] == 4:
        alpha = image[:, :, 3:4].astype(numpy.float32) / 255.0
        rgb = image[:, :, :3].astype(numpy.float32) * alpha + 255.0 * (1 - alpha)
        image = rgb.astype(numpy.uint8)
    if image.ndim == 3:
        image = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    return image


def render_svg_cairo(svg, png, size):
    cairosvg.svg2png(url=svg, write_to=png, output_width=size, output_height=size,
                     background_color="white")


def render_svg_chrome(svg, png, size):
    page = png[:-4] + ".html"
    with open(page, "w") as html:
        html.write('<!doctype html><html><body style="margin:0;background:#fff">'
                   f'<img src="file://{os.path.abspath(svg)}" width="{size}" '
                   f'height="{size}" style="display:block"></body></html>')
    subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                    "--force-device-scale-factor=1", f"--window-size={size},{size + 200}",
                    f"--screenshot={png}", "file://" + page],
                   check=True, capture_output=True)


def render_pdf(pdf, png):
    base = png[:-4]
    subprocess.run(["pdftoppm", "-r", "72", "-singlefile", "-png", pdf, base],
                   check=True, capture_output=True)


def centre_mismatches(render, reference, modules, ppm):
    if render.shape != reference.shape:
        return None
    centres = numpy.arange(modules) * ppm + ppm // 2
    a = render[numpy.ix_(centres, centres)] < 128
    b = reference[numpy.ix_(centres, centres)] < 128
    return int(numpy.count_nonzero(a != b))


renderers = [("cairosvg", "svg"), ("poppler", "pdf")]
if chrome:
    renderers.append(("chrome", "svg"))
failures = 0
summary = {name: [0, 0, 0] for name, _ in renderers}
with tempfile.TemporaryDirectory() as tmp:
    for line in open(os.path.join(root, "manifest.txt")):
        name, modules, ppm, text = line.rstrip("\n").split(" ", 3)
        modules, ppm = int(modules), int(ppm)
        size = modules * ppm
        reference = load_gray(os.path.join(root, name + ".pgm"))
        for renderer, kind in renderers:
            png = os.path.join(tmp, f"{renderer}-{name}.png")
            source = os.path.join(root, f"{name}.{kind}")
            if renderer == "cairosvg":
                render_svg_cairo(source, png, size)
            if renderer == "chrome":
                render_svg_chrome(source, png, size)
            if renderer == "poppler":
                render_pdf(source, png)
            image = load_gray(png)[:size, :size]
            mismatches = centre_mismatches(image, reference, modules, ppm)
            decoded = any(d.detectAndDecode(image)[0] == text for d in detectors)
            stats = summary[renderer]
            stats[0] += 1
            stats[1] += 1 if mismatches == 0 else 0
            stats[2] += 1 if decoded else 0
            if mismatches != 0:
                failures += 1
                print(f"{renderer} {name}: centre mismatches {mismatches}")
for renderer, (total, identical, decoded) in summary.items():
    print(f"{renderer}: {identical}/{total} identical at module centres, "
          f"{decoded}/{total} decoded by OpenCV")
sys.exit(1 if failures else 0)
