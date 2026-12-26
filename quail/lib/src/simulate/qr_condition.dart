/// A way a camera can see a code badly (ADR 0048), with the levels the
/// scan simulator tries, mildest first.
enum QrCondition {
  /// Out of focus: blur radius in modules.
  blur([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.8, 1], 'modules of blur'),

  /// Seen at an angle: degrees off straight on.
  tilt([0, 15, 30, 45, 55, 65, 75], 'degrees of tilt'),

  /// A shine on the surface: highlight strength, 0 to 1.
  glare([0.2, 0.4, 0.6, 0.8, 0.9, 1], 'glare strength'),

  /// Low light: share of full brightness left, with sensor noise.
  dim([0.5, 0.25, 0.12, 0.06, 0.03, 0.015], 'of full light'),

  /// Far away: camera pixels per module.
  distance([6, 4, 3, 2.5, 2, 1.5, 1.2, 1], 'pixels per module');

  new(this.levels, this.unit);

  /// Levels tried, mildest first.
  final List<double> levels;

  /// What a level counts.
  final String unit;
}
