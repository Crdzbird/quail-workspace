# ADR 0073: Anchored overlays

Status: Accepted (2026-12-26)

## Context

Feature 40 of the roadmap to 1.0, second wave: apps want to show
something on the code itself in the camera view, such as a price on a
shelf label or the name of a table on a menu code, and have it stay on
the code while the phone moves. The scanner already knows where the code
is: every `QrReadResult` carries its four corners in frame pixels, top
left, top right, bottom right and bottom left of the symbol as read, and
`ScannerController.frame` publishes each frame's results. The preview's
`PreviewGeometry` and the scanner's `QrFit` map frame pixels into the
view (`QrViewport`).

## Decision

- `anchorMatrix(corners, size)` builds the `Matrix4` that maps a box of
  `size` onto a quadrilateral: the square to quad homography in closed
  form (P. Heckbert), divided by the box size, with the projective row in
  the matrix's last row so Flutter's perspective division draws it. A
  degenerate quadrilateral maps everything to its first corner.
- `AnchorSmoother` eases the corners across frames: each frame moves the
  shown corners half of the way (`smoothing`) toward the corners read; a
  jump of the centre by more than half the code's size (`snap`) snaps at
  once, as a new code would; a code missing for up to three frames
  (`holdFrames`) stays, then is gone. It smooths in frame pixels, so a
  change of layout does not disturb it.
- `QuailAnchor` is the widget: it listens to a `ValueListenable` of
  `QrScanFrame`s, smooths the corners of the first decoded code, maps
  them into its own size through the preview geometry and fit, and draws
  its child, laid out in a box of `size`, through the matrix. With a
  mirrored preview (front cameras) it swaps left and right corners so the
  child stays readable. `QuailAnchor.of(controller)` takes a scanner's
  controller and its preview source.
- The anchor sits in a `Stack` over `QuailScanner`, at the same size and
  fit, instead of inside the scanner's own layer stack: it is wired to the
  scanner through the controller's frames, any number of anchors can
  share one scanner, and the scanner's constructor and files stay as they
  are.

## Verification

- For four quadrilaterals (axis aligned, tilted, rotated and a
  trapezoid), the matrix maps the box's four corners onto the code's
  corners with a largest error of 0.0 pixels as measured, and
  maps the box centre onto the crossing of the quadrilateral's
  diagonals, which a true perspective must; the tests allow 1e-9.
- The smoother, with a hold of two frames, moves 10 pixels of motion by
  5, then 7.5; snaps a 300 pixel jump; holds two frames, then drops the
  code.
- Widget tests feed hand-made results: the pinned child's four corners
  land on the result's corners, follow a 10 pixel move halfway, vanish
  after four empty frames, and swap sides in a mirrored preview. A widget
  test with a fake camera source and the real reader pins the child on a
  rendered code at (76, 66), its symbol's top left corner.
- The gallery shows a code tilting up to 50 degrees and sliding, with a
  card pinned onto it by the same matrix.

## Consequences

- The smoothing trades lag for calm: at 0.5 the shown corners cover 7/8
  of a step in three frames. Apps can set `smoothing` to 1 for no lag.
- Only the first decoded code is anchored; the overlay disappears when
  the reader loses the code, after the hold.
- The matrix is a plane-to-plane perspective: on a curved surface such as
  a bottle the child follows the corners, not the curve.
- The pinned child is drawn through a perspective transform and may look
  soft when the code is small or steeply tilted.
