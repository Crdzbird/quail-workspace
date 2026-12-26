/// Braille dimensions of tactile codes in millimetres (ADR 0067), inside
/// the ranges of Table 703.3.1 of the 2010 ADA Standards for Accessible
/// Design.
abstract final class BrailleSize {
  /// Dot base diameter, 1.5 to 1.6: the dome's base is a 16-sided
  /// polygon of this radius at its corners (1.56 across corners, 1.53
  /// across flats).
  static const double dotRadius = 0.78;

  /// Dot height, 0.6 to 0.9.
  static const double dotHeight = 0.75;

  /// Centre to centre of two dots in a cell, 2.3 to 2.5.
  static const double dotSpacing = 2.4;

  /// Centre to centre of matching dots in neighbouring cells, 6.1 to 7.6.
  static const double cellSpacing = 6.6;

  /// Space from braille to any other raised element, at least 9.5
  /// (703.3.2), here measured edge to edge.
  static const double clearance = 9.5;

  /// Plate margin around the label.
  static const double margin = 4;

  /// Sides of a dot's base polygon; a multiple of 4.
  static const int sides = 16;

  /// Flat rings the dome is built of.
  static const int tiers = 4;
}
