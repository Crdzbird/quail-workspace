# ADR 0072: Scan doctor

Status: Accepted (2026-12-26)

## Context

Feature 39 of the roadmap to 1.0, second wave: when a code does not
scan, people see nothing happen and do not know why. quail already has
the pieces of an answer: scan hints with their thresholds (`QrHintPolicy`),
the unused error correction the reader reports and print grading samples
(ADR 0062), and the conditions of the scan simulator (ADR 0048) and the
damage map (ADR 0047). The scan doctor puts them together for one photo.

## Decision

- `diagnoseScan(photo)` returns a `QrDiagnosis`: whether the live
  pipeline (`QrReadPipeline.balanced` by default) reads the photo as it
  is, the payload and unused error correction when the doctor could read
  it at all, and a list of `QrFinding`s, most severe first. Each finding
  has a `QrProblem`, a severity from 0 (harmless) to 1 (enough on its own
  to stop the read), the evidence measured, and the problem's plain fix
  sentence. Problems that a camera can fix carry the matching `ScanHint`.
- The doctor looks harder than the scanner. It first looks for the
  symbol with the still image pipeline, keeping symbols found but not
  decoded. When nothing decodes, it tries changes to the photo in order,
  each read with the same pipeline: inverting, mirroring, evening out the
  light (each pixel against a heavily blurred copy), stretching the
  contrast after a light smoothing, sharpening (an unsharp mask) and
  zooming in (the centre, at most 1365 pixels, enlarged three times). The
  first change that makes the photo decode points at a cause.
- On the symbol found, the doctor samples every module centre and a ring
  of quiet zone through the symbol's corners, as print grading does, and
  measures:
  - module size in pixels against the policy's target and minimum (too
    small);
  - the longest side over the shortest against the policy's perspective
    limit (tilted);
  - the paper's brightness, the 95th percentile of the samples (dim);
  - contrast between ink and paper when the paper is bright (low
    contrast);
  - the share of modules whose whole 3 by 3 neighbourhood is washed out
    toward the paper (glare);
  - the 10th percentile of module modulation (blurry), discounted below
    4 pixels per module, where softness comes from size, and by glare,
    which also flattens modules;
  - error correction used up (damaged), scaled down by the worst imaging
    finding, so damage is named only when the photo itself looks fine.
- A change that made the photo decode gets a finding of at least 0.5,
  more when the measurement agrees. Inverted and mirrored symbols get 0.7:
  quail reads them, many scanners do not. When nothing is found, the
  doctor says so (0.5) and adds a dim finding when the frame's mean
  brightness is under the policy's minimum. Findings under 0.1 are left
  out; a photo is healthy when it reads with none.

## Verification

Tests render `https://example.com/doctor/0042` (version 3, 29 modules)
at 8 pixels per module with the simulator's margin, 444 pixels square,
damage it with the simulator's and the damage map's own operations, and
diagnose it. On this Mac (VM, macOS arm64):

| Photo | Live read | Top finding | Evidence | Time |
|---|---|---|---|---|
| clean | yes | none | | 8 ms |
| blur radius 4 | no | blurry 0.97 | reads after sharpening | 69 ms |
| dim 0.06 with noise | no | dim 1.00 | reads after stretching the contrast | 59 ms |
| glare 1 then 0.5 | no | glare 1.00 | reads after evening out the light | 27 ms |
| shrunk to 0.15 | no | too small 1.00 | 1.2 pixels per module | 1 ms |
| scratched until it fails | no | damaged 1.00 | all error correction used up | 39 ms |
| inverted | yes | inverted 0.70 | light modules on a dark background | 4 ms |
| mirrored | yes | mirrored 0.70 | a mirror image | 1 ms |
| tilted 70 degrees | yes | tilted 1.00 | longest side 3.10 times the shortest | 1 ms |
| blur radius 3 | yes | blurry 0.57 | module modulation 27% | 1 ms |

The tests check that the five failing photos do not read live and get
the right top finding above 0.9, that the four readable ones get theirs,
that quail's fast pass does not read the inverted photo, that a clean
RGBA photo is healthy, and that an empty black frame gives dim, then
not found. They pass on the VM and in Chrome with dart2js and dart2wasm.

## Consequences

- Every threshold was tuned on these synthetic renderings only. Real
  photos mix faults and add others (motion blur, curved surfaces, moire);
  the ranking needs checking against a corpus of real failing photos.
- A change can make a photo read by chance: the light smoothing of the
  contrast stretch also rescued the scratched photo, so its findings list
  dim at 0.5 under damaged at 1.00.
- Photos the doctor cannot find a symbol in at all (shrunk to 0.1, tilted
  72 degrees, glare applied twice at full strength) only get not found,
  plus dim when dark; the doctor explains what it can measure.
- The doctor reads the photo several times; a failing photo of 444 pixels
  takes up to about 70 ms on the VM, so it suits a frozen frame or a
  picked image rather than every live frame.
