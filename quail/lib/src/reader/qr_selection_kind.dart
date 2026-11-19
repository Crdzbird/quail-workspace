/// Which of a frame's codes a scan reports (R16).
enum QrSelectionKind {
  /// The first code found.
  first,

  /// Every code.
  all,

  /// The code whose centre is nearest the frame's centre.
  nearestToCenter,

  /// The code covering the largest area.
  largest,

  /// Every code whose centre lies inside a window.
  insideWindow,
}
