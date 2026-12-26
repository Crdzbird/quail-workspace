/// Why a custom glyph may not scan (ADR 0050).
enum QrGlyphIssue {
  /// Covers less than half its cell: too little ink for a dark module.
  tooThin,

  /// Leaves part of the cell's middle third empty, where scanners sample.
  openCentre,

  /// Reaches outside its cell, where it can darken a light neighbour.
  outsideCell,
}
