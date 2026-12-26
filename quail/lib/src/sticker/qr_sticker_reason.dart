/// Evidence that a code was stuck over another one (ADR 0074), with the
/// weight it adds to the risk.
enum QrStickerReason {
  /// Another code, read or only detected, overlaps the code's quiet zone.
  secondCode(0.7),

  /// A finder pattern that belongs to no code found shows near the code,
  /// as when a sticker leaves part of the code under it visible.
  partialCode(0.5),

  /// A dark line runs along a side inside the quiet zone, as a sticker's
  /// shadow does; a frame printed inside the quiet zone looks the same.
  shadow(0.5),

  /// The light around the code changes within its quiet zone on two or
  /// more sides, as at a sticker's edge; a printed quiet zone narrower
  /// than 3.5 modules looks the same.
  stickerEdge(0.3),

  /// The surroundings differ in brightness or texture from the quiet zone
  /// on three or more sides; honest codes printed on busy posters show
  /// this too.
  surroundingsBreak(0.2);

  new(this.weight);

  /// How much this evidence alone raises the risk, 0 to 1.
  final double weight;
}
