# ADR 0059: Motion exports

Status: Accepted (2026-12-26)

## Context

Feature 26 of the roadmap to 1.0: quail's reveal and morph animations
(ADR 0016) live in the widget; marketing pages, chats and slides want them
as files. An animation is also a risk: a frame that does not scan is fine
mid-reveal but not as the frame people see last.

## Decision

- `motionFrames(code, from:)` plans the code as the exporters do (ADR 0051),
  builds the same transition as the widget (`buildTransition`, with the
  module shader), and paints each frame at the motion curve's progress
  with the background, `paintTransition` while moving and `paintCode` for
  the settled frame.
- `codeGif(code, from:, frames:, size:, fps:, hold:)` writes those frames
  as a looping GIF89a: one global palette of the 256 most common colours
  at 5 bits per channel (each the mean of its pixels), every pixel mapped
  to its nearest entry, GIF's variable width LZW with resets when the
  table fills, and the last frame held for `hold`.
- Every frame is read back with quail's reader; `QrMotionGif.reads` says
  which frames scan and `readableFrom` the frame from which all later ones
  do.
- Animated SVG and Lottie are not written: both would need the shader's
  per-module effects rebuilt in another format, and a GIF of the real
  rendering is what every platform shows.

## Verification

Flutter's own GIF decoder returns exactly the palette colours of every
encoded pixel, for a reveal and for 220 by 200 noise frames that reset the
LZW table many times. With the shader, 24 frame reveals of
`https://pub.dev/packages/quail` scan from frame 7 with fade, 12 with
ripple and 16 with typewriter, in 77 KB or less.

## Consequences

- Gradients band in a 256 colour palette; the scan check covers the
  result as written, banding included.
