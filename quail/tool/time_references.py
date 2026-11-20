"""Times the reference decoders on the Commons photographs (ADR 0018).

Runs each decoder of tool/label_commons.py on every counted photo, one
thread, and prints the labeled codes it reads with p50 and p95 latency,
in the same table shape as tool/evaluate_commons.dart.

Usage: python3 -I tool/time_references.py
"""

import hashlib
import pathlib
import sys
import time

import cv2
import numpy
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import label_commons  # noqa: E402

ROOT = label_commons.ROOT


def tsv(name):
    lines = (ROOT / "commons" / name).read_text().splitlines()[1:]
    return [line.split("\t") for line in lines]


def main():
    cv2.setNumThreads(1)
    review = tsv("review.tsv")
    excluded = {r[0] for r in review if r[2] == "exclude"}
    skip = {(r[0], r[1]) for r in review if r[2] == "duplicate"}
    labels = {}
    for r in tsv("labels.tsv"):
        if r[0] not in excluded and (r[0], r[1]) not in skip:
            labels.setdefault(r[0], set()).add(r[1])
    ids = [r[0] for r in tsv("manifest.tsv") if r[0] not in excluded]
    print("| Decoder | Photos | Codes | p50 | p95 |")
    print("|---|---|---|---|---|")
    for name, decode in label_commons.DECODERS.items():
        times, photos, codes = [], 0, 0
        for image_id in ids:
            with Image.open(label_commons.CACHE / f"{image_id}.pgm") as img:
                gray = numpy.asarray(img)
            start = time.perf_counter()
            texts = label_commons.safely(name, image_id, decode, gray)
            times.append(time.perf_counter() - start)
            found = {hashlib.sha256(t.encode("utf-8")).hexdigest()
                     for t in texts if t}
            hits = len(found & labels.get(image_id, set()))
            photos += 1 if hits else 0
            codes += hits
        times.sort()
        ms = [times[round((len(times) - 1) * q)] * 1000 for q in (0.5, 0.95)]
        print(f"| {name} | {photos} | {codes} | {ms[0]:.1f} ms "
              f"| {ms[1]:.1f} ms |", flush=True)


if __name__ == "__main__":
    main()
