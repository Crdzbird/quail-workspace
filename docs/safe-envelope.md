# The safe envelope

Styles inside the safe envelope are shown by the regression suite to decode
with zxing-cpp v3.1.1 and with the quail reader without its second chance
(ADR 0022). Outside it a code may still read, but nothing promises it, and
debug builds print a warning once per style.

## Bounds

| Part | Inside the envelope |
|---|---|
| Data and timing modules | connected or liquid at any radius; square, rounded, circle or diamond at a scale of 0.8 or more; horizontal or vertical bars at a scale of 0.5 or more; chains at a scale from 0.6 to 0.8 |
| Finder frames | square, or rounded with every corner radius up to 1.5 modules |
| Finder balls | square, rounded or circle |
| Alignment patterns | any frame and ball except drawn as data |
| Quiet zone | 2 modules or more (ISO/IEC 18004 asks for 4); not checked for `SilhouetteFit.seamless`, whose finder guard keeps every measured code readable (ADR 0024) |
| Silhouettes | any, including custom outlines and figures placed at their widest spot, with any fit and outer padding, decorated with modules or rings at any band |
| Logo | accepted by `solveLogo` with a budget of one half or less |
| Contrast | worst WCAG ratio between dark and light of 3 or more, taking the worst colour of a palette |
| Module size | 3 device pixels or more |
| Colours | dark modules on a light background; no shader brush |

Measurements behind each bound: `benchmarks/analyzer-m9.md`, for bars,
chains and figures `benchmarks/figures-0025.md`, and for rings
`benchmarks/rings-0026.md`.

## Checking a style

```dart
final violations = QrSafeEnvelope(
  code: code,
  logo: logo,
  contrast: 4.2,
  modulePixels: 5,
).check(style);
```

An empty list means inside. Contrast and module size are checked only when
given; a logo needs the code it sits on.

## Debug warnings

In debug builds `QrRenderer.geometry` reports a style outside the envelope,
and `QuailCode` reports what its logo, colours and brushes add. Each
distinct style and set of reasons is reported once through
`quailDebugEnvelope`, which prints by default; replace it to route the
warnings elsewhere or to silence them. Release builds never check.

## Beyond the envelope

- `QrAnalyzer` (and `analyzeScene` in Flutter) scores any drawn code and
  says which checks are past their thresholds.
- `QrVerifier` (and `verifyScene`) renders the code and reads it back.
- The quail reader's second chance (ADR 0018) reads many styles outside the
  envelope, such as finders drawn as gapped modules; other scanners do not
  have it.
