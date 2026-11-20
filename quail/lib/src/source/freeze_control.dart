/// A source whose preview can hold its last image, for example after a
/// result.
abstract interface class FreezeControl {
  /// Holds the preview on its current image.
  Future<void> freeze();

  /// Lets the preview move again.
  Future<void> unfreeze();
}
