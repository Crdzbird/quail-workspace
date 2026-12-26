# ADR 0086: Invisible screen codes

Status: Accepted (2026-12-26)

## Context

Feature 53 of the roadmap to 1.0, final round: a code on a screen that
people do not see while a phone camera reads it, for a kiosk, a slide
or a video call that should not show a black and white square. Two
complementary frames alternated faster than the eye follows look like
their average, while a camera with a short exposure catches one frame,
or part of one, at a time.

This feature is simulated only. Nothing here was tried on a real
screen or phone. Real screens may flicker visibly with it, and real
cameras may not read it; it needs tests on real devices before anyone
relies on it, and before it is shown to people who may be sensitive to
flicker.

## Decision

- `screenFrames(code, scale:, quietZone:, level:, delta:, picture:)`
  makes `QrScreenFrames`. Light modules and the quiet zone show the
  background, a flat grey `level` (128) or a `picture` of grey pixels,
  in both frames. Dark modules flicker: `screenLevels(background,
  delta)` adds the linear light of `delta` levels (8) in the first frame
  and takes the same light away in the second, so by the Talbot-Plateau
  law, which says a light flickering fast enough looks as bright as its
  mean, the eye sees the background. Only the dark modules flicker, so a
  camera finds the code where pixels change, whatever the phase it
  caught. Near black and white the step shrinks to the light there is.
- Photosensitivity: WCAG 2.2 counts a pair of opposing changes in
  relative luminance of 10% of the maximum or more as a flash.
  `screenLevels` throws an `ArgumentError` when the two frames would
  differ by `maxScreenSwing`, 0.1, or more, so a screen code never makes
  a flash in that sense, at any rate.
- `perceived()` is the frames' mean in linear light; `residue` its
  largest difference from the background in grey levels, what would
  stay visible on an ideal screen.
- `QrScreenCamera` simulates a phone camera: a rolling shutter whose
  rows start `readout` (20 ms) apart from top to bottom, each exposed
  for `exposure`, `framesPerSecond` captures from `start`, Gaussian
  noise of `noise` levels (2). The screen shows the first frame on even
  refreshes and the second on odd ones, updating its rows from top to
  bottom over each refresh; each camera row sees the matching screen
  row and gathers linear light over its exposure.
- `readScreenCode(captures, width, height)` reads consecutive captures:
  the most each pixel changed between consecutive captures, then each
  pair's change, then each capture's distance from its median grey
  (for a flat background when every capture caught the same phase);
  each is scaled so its 98th percentile is black, smoothed by a 1 pixel
  box blur and read with the thorough pipeline.
- `QuailScreenCode` in quail_flutter paints the code's dark modules in
  the first or the second level on alternate display refreshes, driven
  by a ticker, while `flickering` (off by default). It flickers only
  while each refresh comes within 1/`minRefreshRate` seconds of the
  last (80 by default); on slower displays and after a dropped frame it
  shows the steady grey, which is the same mean light, so a hiccup does
  not pulse.

## Verification

- Tests: at every level from 0 to 255 the two levels of delta 4 average
  back to the level in linear light and swing less than 0.1; delta 6 is
  refused exactly at levels 243 to 249, and delta 13 at 128. On grey
  128 with delta 8 the perceived mean is 128 everywhere (residue 0),
  the swing 0.0617, the second frame alone reads with the still image
  pipeline, and the mean does not.
  On a ramp from 0 to 255 delta 6 gives residue 0 and delta 8 is
  refused. A rolling shutter at 1/2000 s on a 90 Hz screen reads; a
  single capture at 1/8000 s of a 60 Hz screen reads; an exposure of two refreshes at 120 Hz sees only 128 and
  does not read. In quail_flutter, frames captured from the widget every
  8,333 microseconds (120 Hz) alternate and read; every 16,667 (60 Hz)
  they stay flat grey and do not; a delta of 20 throws. The quail tests
  pass on the VM and in Chrome compiled to JavaScript and to
  WebAssembly.
- `dart run tool/screen_study.dart`, a level H code of version 4 at 4
  pixels a module. Largest delta the swing limit allows: 25 at level
  64, 12 at 128, 8 at 192, 6 at 240; at 16, none up to 127 reaches the
  limit. On grey 128 the swing is 0.0146, 0.0292, 0.0438, 0.0617, 0.0763
  and 0.0940 for deltas 2, 4, 6, 8, 10 and 12, all with residue 0.
- Reads out of 3 start phases, 6 captures each, noise 2, for exposures
  of 1/8000, 1/2000, 1/500, 1/250, 1/120 and 1/60 s:

  | Delta | Camera fps | Screen Hz | Reads |
  |---|---|---|---|
  | 4 | 30 | 60 | 0 0 0 0 0 0 |
  | 4 | 30 | 90 | 3 3 1 1 1 0 |
  | 4 | 30 | 144 | 3 3 3 3 0 0 |
  | 4 | 60 | 60 | 3 3 3 3 2 1 |
  | 8 | 30 | 60 | 3 3 3 3 2 1 |
  | 8 | 29.97 | 60 | 3 3 3 3 2 1 |
  | 8 | 30 | 90 | 3 3 1 3 1 1 |
  | 8 | 30 | 120 | 3 3 2 0 0 0 |
  | 8 | 30 | 144 | 3 3 3 3 3 0 |
  | 8 | 60 | 60 | 3 3 3 3 2 1 |
  | 8 | 60 | 120 | 3 3 2 0 0 0 |
  | 12 | 30 | 120 | 3 3 2 0 0 0 |
  | 12 | 60 | 60 | 3 3 3 3 3 2 |

  Delta 4 read 2 of 3 at 1/8000 and 1/2000 s at 30 on 120 and 60 on
  120, and none at 29.97 on 60. With delta 8, 30 fps on 90 Hz, noise 0,
  2, 4 and 8 gave 3 3 2 3, 3 3 1 3, 3 3 1 1 and 1 1 1 1 for the four
  shortest exposures. Under the ramp the dark modules sit on levels 25
  to 229; delta 4 swings 0.0619 and reads 3 2 1 1, delta 6 swings
  0.0929 and reads 3 3 1 2, both with residue 0.

## Consequences

- Simulated only, as the context says: displays are not instant (LCD
  response times differ between rising and falling, OLEDs dim with
  pulse width modulation), their gamma is not exactly sRGB, frames drop,
  and the eye moves: when it sweeps across the screen the two frames
  land on different places of the retina and the code can show as a
  faint pattern. Any of these leaves a visible residue that the ideal
  model's 0 hides. Test on real screens, with real people, before use.
- Flicker frequency: the widget alternates every refresh, so the
  flicker is half the display rate, 40 Hz at the 80 frames a second
  minimum, which some people can see. Safety rests on the amplitude,
  kept below the WCAG flash step, and on the widget never starting by
  itself. Apps should still warn users and let them turn it off.
- Longer exposures blur the two frames together: at 120 Hz exposures of
  1/250 s and longer read nothing; with delta 8 at 60 and 90 Hz, 1/120 s
  read in 1 or 2 phases of 3; an exposure of exactly two refreshes
  averages the frames away. Phone cameras pick their own exposure, so a
  reader app would have to ask for a short one.
- Small deltas fall into sensor noise, and level H costs capacity; the
  rows where an exposure straddles a refresh evenly lose the code, a
  band that error correction must absorb.
- With quail's reader only the second frame reads on its own; the first
  shows the code in reverse, brighter dark modules on grey. A camera
  app without `readScreenCode` mostly sees nothing, by design.
