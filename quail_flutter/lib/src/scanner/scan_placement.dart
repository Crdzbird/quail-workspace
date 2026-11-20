/// Where a scan window sits (ADR 0020).
enum ScanPlacement {
  /// At the window's given rectangle.
  fixed,

  /// Centred in the view.
  centered,

  /// Centred at first; the user can drag it.
  draggable,

  /// Moves to the code being tracked.
  followCode,
}
