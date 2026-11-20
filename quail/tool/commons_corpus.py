"""Photographs of QR codes from Wikimedia Commons (ADR 0018, R25).

select: draws a seeded random sample from commons_candidates.tsv (the
  survey of Category:Photographs of QR codes and its subcategories, all
  files with a free license and a named author) and writes
  commons/manifest.tsv.
fetch: downloads each file of the manifest (the 1920 pixel wide copy) at
  one request every five seconds (backing off when the server answers
  with anything but 200), checks or records its SHA-256, applies the EXIF
  orientation and stores only a gray PGM in .cache/commons/. The JPEG and
  its metadata are deleted; no image is committed.

Usage:
  python3 -I tool/commons_corpus.py select COUNT SEED
  python3 -I tool/commons_corpus.py fetch
"""

import hashlib
import pathlib
import random
import subprocess
import sys
import time

from PIL import Image, ImageOps

ROOT = pathlib.Path(__file__).resolve().parent.parent / "test" / "photo_corpus"
MANIFEST = ROOT / "commons" / "manifest.tsv"
CACHE = ROOT / ".cache" / "commons"
AGENT = "quail-corpus-fetch/0.1 (research script)"
HEADER = ["id", "title", "license", "author", "page", "download", "sha256"]


def read_tsv(path):
    lines = path.read_text().splitlines()
    keys = lines[0].split("\t")
    return [dict(zip(keys, line.split("\t"))) for line in lines[1:]]


def write_manifest(rows):
    MANIFEST.parent.mkdir(exist_ok=True)
    body = ["\t".join(HEADER)]
    body += ["\t".join(row.get(k, "") for k in HEADER) for row in rows]
    MANIFEST.write_text("\n".join(body) + "\n")


def select(count, seed):
    pool = sorted(read_tsv(ROOT / "commons_candidates.tsv"),
                  key=lambda r: r["title"])
    picked = sorted(random.Random(seed).sample(pool, count),
                    key=lambda r: r["title"])
    rows = [{**r, "id": f"C{i + 1:03d}"} for i, r in enumerate(picked)]
    write_manifest(rows)
    print(f"selected {len(rows)} of {len(pool)}")


def download(url, path):
    for wait in (5, 60, 120, 300, 300):
        time.sleep(wait)
        status = subprocess.run(
            ["curl", "-sSL", "-A", AGENT, "-o", str(path),
             "-w", "%{http_code}", url],
            capture_output=True, text=True).stdout.strip()
        if status == "200":
            return
        print(f"HTTP {status}, waiting", file=sys.stderr, flush=True)
    sys.exit(f"gave up on {url}")


def fetch():
    rows = read_tsv(MANIFEST)
    raw = CACHE / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    for row in rows:
        target = CACHE / f"{row['id']}.pgm"
        if target.exists():
            continue
        jpeg = raw / f"{row['id']}.bin"
        download(row["download"], jpeg)
        digest = hashlib.sha256(jpeg.read_bytes()).hexdigest()
        if row["sha256"] and row["sha256"] != digest:
            jpeg.unlink()
            sys.exit(f"{row['id']}: checksum differs from the manifest")
        row["sha256"] = digest
        with Image.open(jpeg) as img:
            ImageOps.exif_transpose(img).convert("L").save(target)
        jpeg.unlink()
        write_manifest(rows)
        print(row["id"], digest[:12], flush=True)


def main():
    if sys.argv[1:2] == ["select"]:
        select(int(sys.argv[2]), int(sys.argv[3]))
        return
    if sys.argv[1:2] == ["fetch"]:
        fetch()
        return
    sys.exit(__doc__)


if __name__ == "__main__":
    main()
