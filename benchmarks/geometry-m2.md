# Geometry and export benchmarks (M2)

Recorded 2026-11-19. Machine: Apple M3 Max. Build: `quail/native_test`,
Homebrew clang 23.1.4, Release (`-O3`). Tool: `encode_bench`. Times cover
`BuildGeometry` plus `SerializeIr` for a full 10-H (119 bytes) and 40-L
(2953 bytes) symbol with default eyes and a 4-module quiet zone.

| Data style | Version | p50 | p95 | Path IR bytes | SVG bytes |
|---|---|---|---|---|---|
| squares | 10 | 101.8 us | 112.8 us | 23304 | 15145 |
| circles | 10 | 81.0 us | 91.7 us | 162888 | 141203 |
| liquid | 10 | 118.2 us | 130.1 us | 68100 | 58679 |
| squares | 40 | 1035.2 us | 1200.9 us | 221064 | 140979 |
| circles | 40 | 741.9 us | 865.7 us | 1690280 | 1463859 |
| liquid | 40 | 1200.9 us | 1356.7 us | 661024 | 568884 |

Full-size squares are traced as merged outlines (no seams between modules);
before that change version 40 squares took 729 KB of IR and 457 KB of SVG.

The section 8 budget covers path build plus `ui.Path` creation in under one
frame on a mid-range phone. The C++ half is measured above; the `ui.Path`
half and the phone measurement come with M4.

## Render comparison (R7)

`quail/tool/render_check.py` on the 51 catalogue styles at 8 pixels per
module: cairosvg 2.9.1, poppler pdftoppm 26.09.0 and Chrome (headless, `<img>`)
renders are identical to the core rasterizer at every module centre for all
51 styles (51/51 each).

## Decoding styled symbols

- zxing-cpp v3.1.1 reads all 94 symbols inside the envelope (47 styles at
  levels L and H), including rounded, leaf, circle and diamond-ball eyes,
  circle, dot, diamond, connected and liquid modules, the circle silhouette
  and a 1-module quiet zone.
- It reads none of the 8 symbols whose finder patterns are drawn module by
  module with gapped shapes (circle, dots, diamond, rounded). These are
  outside the envelope; the second-chance reader (M7) targets them.
- OpenCV 5.1.0 reads only the styles with square finder frames (25 of 51)
  and none with rounded, leaf or circle frames.
