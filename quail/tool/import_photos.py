"""Imports the photographed corpus from an Android phone (ADR 0018).

Pulls the JPEG photos taken after --since (Unix seconds) from the phone's
camera folder, in capture order, applies their EXIF orientation, scales
them to at most 1600 pixels on the long side, saves them without any
metadata as test/photo_corpus/images/<shot>_<code>_<condition>.jpg, writes
test/photo_corpus/manifest.tsv and gray PGM copies to
test/photo_corpus/.cache/ for tool/evaluate_photos.dart.

Usage: python3 -I tool/import_photos.py --serial SERIAL --since SECONDS
"""

import argparse
import json
import pathlib
import subprocess
import sys
import tempfile

from PIL import Image, ImageOps

ROOT = pathlib.Path(__file__).resolve().parent.parent / "test" / "photo_corpus"
LICENSE = "Apache-2.0, photographed by the project owner for quail"


def shots():
    rows = []
    for line in (ROOT / "SHOT_LIST.md").read_text().splitlines():
        cells = [c.strip() for c in line.strip("|").split("|")]
        if len(cells) == 4 and cells[0].startswith("S") and cells[0][1:].isdigit():
            rows.append((cells[0], cells[1], cells[2]))
    return rows


def adb(serial, *args):
    return subprocess.run(["adb", "-s", serial, *args], check=True,
                          capture_output=True, text=True).stdout


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--serial", required=True)
    parser.add_argument("--since", type=int, required=True)
    args = parser.parse_args()
    listing = adb(args.serial, "shell",
                  "stat -c '%Y %n' /sdcard/DCIM/Camera/*.jpg")
    photos = sorted((int(t), name) for t, name in
                    (line.split(" ", 1) for line in listing.splitlines())
                    if int(t) > args.since)
    plan = shots()
    if len(photos) != len(plan):
        sys.exit(f"found {len(photos)} new photos, expected {len(plan)}; "
                 "nothing imported")
    payloads = {c["id"]: c["payload"] for c in
                json.loads((ROOT / "kit" / "codes.json").read_text())}
    images = ROOT / "images"
    cache = ROOT / ".cache"
    images.mkdir(exist_ok=True)
    cache.mkdir(exist_ok=True)
    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        for (_, remote), (shot, code, condition) in zip(photos, plan):
            local = pathlib.Path(tmp) / "photo.jpg"
            adb(args.serial, "pull", remote, str(local))
            with Image.open(local) as raw:
                img = ImageOps.exif_transpose(raw).convert("RGB")
            img.thumbnail((1600, 1600))
            name = f"{shot}_{code}_{condition}.jpg"
            img.save(images / name, "JPEG", quality=90)
            img.convert("L").save(cache / f"{shot}.pgm")
            rows.append("\t".join([name, shot, code, condition,
                                   payloads.get(code, ""), LICENSE]))
    (ROOT / "manifest.tsv").write_text("\n".join(rows) + "\n")
    print(f"imported {len(rows)} photos")


if __name__ == "__main__":
    main()
