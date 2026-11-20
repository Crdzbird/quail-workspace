"""Labels the Commons photographs with reference decoders (ADR 0018).

Runs three decoders that quail does not ship over every gray image in
.cache/commons/ and writes commons/labels.tsv: one row per distinct
payload with the decoders that read it. Payloads are stored as the SHA-256
of their UTF-8 text and their length, never as text: some photographed
codes carry personal data. OpenCV's two detectors share no
code with quail; the zxing-cpp Python binding is the same library as
quail's primary pass, so a payload is "independent" only when an OpenCV
detector read it.

Needs: pip install opencv-contrib-python-headless zxing-cpp pillow
Usage: python3 -I tool/label_commons.py
"""

import hashlib
import pathlib
import sys

import cv2
import numpy
import zxingcpp
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent / "test" / "photo_corpus"
CACHE = ROOT / ".cache" / "commons"


def zxing(gray):
    found = zxingcpp.read_barcodes(gray, formats=zxingcpp.BarcodeFormat.QRCode)
    return [b.text for b in found if b.valid]


def aruco(gray):
    ok, texts, _, _ = cv2.QRCodeDetectorAruco().detectAndDecodeMulti(gray)
    return list(texts) if ok else []


def wechat(gray):
    texts, _ = cv2.wechat_qrcode_WeChatQRCode().detectAndDecode(gray)
    return list(texts)


def safely(name, image_id, decode, gray):
    try:
        return decode(gray)
    except UnicodeDecodeError:
        print(f"{image_id} {name}: payload is not UTF-8, skipped",
              file=sys.stderr)
        return []


DECODERS = {"zxing-cpp": zxing, "opencv-aruco": aruco, "opencv-wechat": wechat}


def main():
    ids = [line.split("\t")[0] for line in
           (ROOT / "commons" / "manifest.tsv").read_text().splitlines()[1:]]
    rows = ["id\tsha256\tbytes\tdecoders"]
    for image_id in ids:
        with Image.open(CACHE / f"{image_id}.pgm") as img:
            gray = numpy.asarray(img)
        seen = {}
        for name, decode in DECODERS.items():
            for text in safely(name, image_id, decode, gray):
                if text:
                    seen.setdefault(text, []).append(name)
        for text, names in seen.items():
            data = text.encode("utf-8")
            rows.append("\t".join([image_id, hashlib.sha256(data).hexdigest(),
                                   str(len(data)),
                                   ",".join(sorted(set(names)))]))
        print(image_id, len(seen), flush=True)
    (ROOT / "commons" / "labels.tsv").write_text("\n".join(rows) + "\n")


if __name__ == "__main__":
    main()
