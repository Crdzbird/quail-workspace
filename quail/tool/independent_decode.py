# SPDX-License-Identifier: Apache-2.0
# Decodes the samples written by tool/export_samples.dart with OpenCV's
# QRCodeDetector, a decoder that is not part of quail.
# Usage: python3 -I tool/independent_decode.py <samples dir>
import base64
import collections
import sys

import cv2

root = sys.argv[1]
cv2.setLogLevel(0) if hasattr(cv2, "setLogLevel") else None
detectors = [cv2.QRCodeDetector(), cv2.QRCodeDetectorAruco()]
totals = collections.Counter()
by_group = collections.Counter()
failures = []
for line in open(f"{root}/manifest.txt"):
    index, version, ecc, payload = line.split()
    expected = base64.b64decode(payload).decode("utf-8")
    image = cv2.imread(f"{root}/{index}.pgm", cv2.IMREAD_GRAYSCALE)
    texts = [d.detectAndDecode(image)[0] for d in detectors]
    ok = expected in texts
    text = next((t for t in texts if t), "")
    eci = "eci" if not expected.isascii() else "ascii"
    band = "v1-9" if int(version) <= 9 else ("v10-26" if int(version) <= 26 else "v27-40")
    result = "ok" if ok else ("empty" if not text else "mismatch")
    totals[result] += 1
    by_group[(eci, band, result)] += 1
    if not ok:
        failures.append((index, version, ecc, len(expected), bool(text)))
print(f"opencv {cv2.__version__}: {dict(totals)}")
for key in sorted(by_group):
    print(" ", key, by_group[key])
for failure in failures[:20]:
    print("failed", failure)
sys.exit(1 if totals["mismatch"] else 0)
