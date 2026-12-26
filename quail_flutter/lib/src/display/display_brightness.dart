/// Turns the screen up while a code is shown (ADR 0035). quail_flutter has
/// no platform code of its own: implement it with the brightness plugin
/// your app already uses.
abstract class DisplayBrightness {
  /// Lets subclasses be constant.
  const new();

  /// Raises the screen to full brightness.
  Future<void> raise();

  /// Puts the screen back as it was.
  Future<void> restore();
}
