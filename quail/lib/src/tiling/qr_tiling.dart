/// How the tiles of a tiling pattern repeat (ADR 0091).
enum QrTiling {
  /// A square grid: rows and columns of tiles line up.
  square,

  /// A brick wall: every other row is moved half a tile across.
  brick,
}
