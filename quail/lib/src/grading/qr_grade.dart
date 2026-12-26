/// A print quality grade, A best to F failing (ISO/IEC 15415's 4 to 0,
/// ADR 0062).
enum QrGrade {
  /// Fails (0).
  f,

  /// Poor (1).
  d,

  /// Fair (2).
  c,

  /// Good (3).
  b,

  /// Excellent (4).
  a;

  /// The letter, such as `B`.
  String get letter => name.toUpperCase();

  /// The grade of [value] given the lower bounds for A, B, C and D, or the
  /// upper bounds when [lowerIsBetter].
  static QrGrade of(
    double value,
    List<double> bounds, {
    bool lowerIsBetter = false,
  }) {
    for (var i = 0; i < 4; i++) {
      final ok = lowerIsBetter ? value <= bounds[i] : value >= bounds[i];
      if (ok) {
        return QrGrade.values[4 - i];
      }
    }
    return QrGrade.f;
  }
}
