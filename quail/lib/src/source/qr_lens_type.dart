/// The kind of lens, where the platform reports it.
enum QrLensType {
  /// The main wide-angle lens.
  wide,

  /// A telephoto lens.
  telephoto,

  /// An ultra-wide lens, often the one that focuses closest.
  ultraWide,

  /// Not reported by the platform.
  unknown,
}
