/// The six ways to blacken two of a module's four subpixels (ADR 0085),
/// as masks: bit 0 top left, 1 top right, 2 bottom left, 3 bottom right.
/// The complement of each is also in the list.
const List<int> overlayPatterns = [9, 6];

/// Subpixels of border around the noise, where the alignment marks sit.
const int overlayBorder = 7;

/// The alignment marks of a share [side] subpixels square: a cross in
/// each corner of the border, as rectangles x, y, width and height in
/// subpixels.
List<(int, int, int, int)> overlayMarks(int side) => [
  for (final (x, y) in [
    (0, 0),
    (side - overlayBorder, 0),
    (0, side - overlayBorder),
    (side - overlayBorder, side - overlayBorder),
  ]) ...[
    (x, y + overlayBorder ~/ 2, overlayBorder, 1),
    (x + overlayBorder ~/ 2, y, 1, overlayBorder),
  ],
];
