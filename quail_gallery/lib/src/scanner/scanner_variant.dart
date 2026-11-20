/// The scanner set-ups the gallery shows (R21: every layer swapped out).
enum ScannerVariant {
  /// Every default.
  defaults('Defaults'),

  /// Rounded window, pulse and outline, the window follows the code.
  follow('Follow'),

  /// Eye-shaped draggable window, Material controls, custom states.
  custom('Custom'),

  /// No scanner widget: the controller alone.
  headless('Headless');

  new(this.label);

  /// The button text.
  final String label;
}
