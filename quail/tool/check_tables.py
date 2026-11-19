# SPDX-License-Identifier: Apache-2.0
# Checks that the Dart reference tables equal the C++ encoder tables.
# Usage: python3 -I tool/check_tables.py   (from the quail package root)
import re
import sys

cpp = open("src/encoder/tables.cpp").read()
dart = open("lib/src/reference/qr_tables.dart").read()


def cpp_rows(name):
    body = re.search(name + r"[^=]*=\s*\{(.*?)\};\n", cpp, re.S).group(1)
    rows = re.findall(r"\{([^{}]*)\}", body)
    return [[int(x) for x in r.replace("\n", " ").split(",") if x.strip()] for r in rows]


def dart_rows(name):
    body = re.search(r"const String " + name + r" =\n(.*?)';\n", dart, re.S).group(1) + "'"
    text = "".join(re.findall(r"'([^']*)'", body))
    return [[int(v) for v in r.split(",") if v] for r in text.split(";")]


checks = [
    ("_eccPerBlock", [r[1:] for r in cpp_rows("kEccPerBlock")]),
    ("_blocks", [r[1:] for r in cpp_rows("kBlocks")]),
    ("_alignment", cpp_rows("kAlignment")),
]
failed = [name for name, expected in checks if dart_rows(name) != expected]
print("tables differ: " + ", ".join(failed) if failed else "Dart tables equal C++ tables")
sys.exit(1 if failed else 0)
