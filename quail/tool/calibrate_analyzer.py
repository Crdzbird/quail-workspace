"""Calibrates the scannability analyzer's thresholds (ADR 0022).

Reads two CSV files written by `analyzer_eval <seed> <count>`: one to
calibrate on, one held out. Ground truth is zxing-cpp reading both the
clean render and the captured one (the `zxing_clean` and `zxing` columns).
Prints the chosen thresholds and the false
positive and false negative rates on both files.

A false positive is a code the analyzer calls ok that zxing-cpp cannot
read; a false negative is one it calls failing that zxing-cpp reads.

The ideal of each check comes from plain codes (default style), written by
`analyzer_eval <seed> <count> baseline`.

Warn thresholds start just inside fail and tighten towards ideal until at
most `budget` (default 0.01) of the codes called ok are not read.

Each of the first two arguments may list several files separated by
commas, such as a random suite and an envelope suite.

Usage: python3 -I tool/calibrate_analyzer.py calibration.csv held_out.csv
plain.csv [budget]
"""

import csv
import sys

LOWER = 1
HIGHER = -1

# Ground truth: zxing-cpp reads the code both as rendered and after the
# simulated capture (blur and noise), so that ok means readable from near
# and far.
TRUTH = "both"

# name: (direction, ideal, warn, fail). An ideal of None is the worst value
# a plain code has. A warn of None is calibrated. A fail of None is chosen
# from the data: just past the worst value any read code had, so that a
# failing verdict never meets a code zxing-cpp read on the calibration file.
# Fixed values are policy: codewords warn at the logo budget of ADR 0015
# and fail past the error correction capacity; format fails at 4 wrong
# modules, past what BCH(15, 5) repairs; the quiet zone warns under one
# measured module (a silhouette may clip the corners of the envelope's two
# modules to one, ADR 0021) and never fails alone, because the page around
# a code can supply the margin the drawing lacks.
CHECKS = {
    "codewords": (LOWER, 0, 500, 1001),
    "finders": (LOWER, None, None, None),
    "timing": (LOWER, None, None, None),
    "alignment": (LOWER, None, None, None),
    "format": (LOWER, 0, None, 4),
    "quiet_zone": (HIGHER, 4000, 1000, -1),
    "ink": (HIGHER, None, None, None),
}


def load(path):
    rows = []
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            r = {k: (v if k == "id" else int(v)) for k, v in row.items()}
            r["both"] = r["zxing"] & r["zxing_clean"]
            rows.append(r)
    return rows


def beyond(value, limit, direction):
    return value * direction >= limit * direction


def within(value, limit, direction):
    return value * direction <= limit * direction


def fail_from_data(rows, name, direction):
    read = [r[name] for r in rows if r[TRUTH]]
    worst = max(v * direction for v in read)
    return (worst + 1) * direction


def classify(row, thresholds):
    failing = any(
        beyond(row[n], t["fail"], t["dir"]) for n, t in thresholds.items()
    )
    if failing:
        return "failing"
    ok = all(within(row[n], t["warn"], t["dir"]) for n, t in thresholds.items())
    return "ok" if ok else "risky"


def rates(rows, thresholds, truth="both"):
    counts = {"ok": [0, 0], "risky": [0, 0], "failing": [0, 0]}
    for r in rows:
        counts[classify(r, thresholds)][r[truth]] += 1
    return counts


def candidates(rows, t, name, steps=40):
    """Up to `steps` warn values stricter than the current one, spread over
    the values of the rows still inside, never stricter than ideal."""
    d = t["dir"]
    inside = sorted({r[name] * d for r in rows
                     if within(r[name], t["warn"], d)
                     and beyond(r[name], t["ideal"], d)
                     and r[name] != t["ideal"]}, reverse=True)
    picks = inside[:: max(1, len(inside) // steps)]
    return [max(v - 1, t["ideal"] * d) * d for v in picks]


def tighten(rows, thresholds, budget, fixed):
    """Moves warn thresholds towards ideal, each step taking the move that
    removes the most unread codes from ok per read code it removes, until
    unread codes are at most `budget` of the ok codes."""
    while True:
        c = rates(rows, thresholds)
        ok_total = sum(c["ok"])
        if ok_total == 0 or c["ok"][0] <= budget * ok_total:
            return
        best = None
        for name, t in thresholds.items():
            if name in fixed:
                continue
            old = t["warn"]
            for v in candidates(rows, t, name):
                t["warn"] = v
                after = rates(rows, thresholds)
                fp_gone = c["ok"][0] - after["ok"][0]
                tp_gone = c["ok"][1] - after["ok"][1]
                score = fp_gone / (tp_gone + 1)
                if fp_gone > 0 and (best is None or score > best[0]):
                    best = (score, name, v)
            t["warn"] = old
        if best is None:
            return
        thresholds[best[1]]["warn"] = best[2]


def calibrate(rows, plain, budget):
    thresholds = {}
    fixed = set()
    for name, (direction, ideal, warn, fail) in CHECKS.items():
        if ideal is None:
            ideal = max(r[name] * direction for r in plain) * direction
        if fail is None:
            fail = fail_from_data(rows, name, direction)
        if warn is None:
            warn = fail - direction
        else:
            fixed.add(name)
        thresholds[name] = {"dir": direction, "ideal": ideal, "warn": warn,
                            "fail": fail}
    tighten(rows, thresholds, budget, fixed)
    return thresholds


def report(label, rows, thresholds):
    for truth in ("both", "zxing", "zxing_clean"):
        c = rates(rows, thresholds, truth)
        total = len(rows)
        fp = c["ok"][0]
        fn = c["failing"][1]
        print(f"{label} ({truth}): {total} codes, ok {sum(c['ok'])} "
              f"(not read {fp}), risky {sum(c['risky'])} "
              f"(read {c['risky'][1]}), failing {sum(c['failing'])} "
              f"(read {fn}); false positives {fp}/{sum(c['ok'])}, "
              f"false negatives {fn}/{sum(c['failing'])}")


def main():
    calibration = [r for path in sys.argv[1].split(",") for r in load(path)]
    held_out = [r for path in sys.argv[2].split(",") for r in load(path)]
    plain = load(sys.argv[3])
    budget = float(sys.argv[4]) if len(sys.argv) > 4 else 0.01
    thresholds = calibrate(calibration, plain, budget)
    for name, t in thresholds.items():
        print(f"{name}: ideal {t['ideal']}, warn {t['warn']}, fail {t['fail']}")
    report("calibration", calibration, thresholds)
    report("held out", held_out, thresholds)


if __name__ == "__main__":
    main()
