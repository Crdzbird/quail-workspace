/// A source with optical or digital zoom.
abstract interface class ZoomControl {
  /// The smallest zoom factor.
  double get minZoom;

  /// The largest zoom factor.
  double get maxZoom;

  /// The current zoom factor.
  double get zoom;

  /// Sets the zoom factor, clamped to [minZoom] and [maxZoom].
  Future<void> setZoom(double factor);
}
