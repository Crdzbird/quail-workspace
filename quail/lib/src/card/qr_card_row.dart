/// A row of the phone test card (ADR 0083): what gets harder from left to
/// right.
enum QrCardRow {
  /// Smaller modules, in millimetres at the stated print size.
  size('S', 'Module size'),

  /// Lower contrast: dark ink fades towards the paper.
  contrast('C', 'Contrast'),

  /// More blur printed into the code itself.
  blur('B', 'Printed blur'),

  /// Styled module shapes at a small module size.
  shape('T', 'Module shapes');

  new(this.letter, this.title);

  /// The letter that names the row in payloads and on the card.
  final String letter;

  /// The row's heading on the card.
  final String title;
}
