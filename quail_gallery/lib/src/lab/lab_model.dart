import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/lab/lab_colours.dart';

/// Everything the pattern lab can set; listeners hear every change.
final class LabModel extends ChangeNotifier {
  /// The pattern, or null for plain module shapes.
  QrPatternStyle? style = QrPatternStyle.spiral;

  /// Distance between lines or dots, in modules.
  double pitch = 0.25;

  /// Ribbon width over light modules.
  double light = 0.12;

  /// Ribbon width over dark modules.
  double dark = 1.05;

  /// Whether the pattern runs through the finder patterns.
  bool patternedFinders = false;

  /// The outline, by its name in `labOutlines`.
  String outline = 'circle';

  /// What the outline must contain.
  SilhouetteFit fit = SilhouetteFit.seamless;

  /// Finder frame shape.
  EyeShape frame = EyeShape.rounded;

  /// Corner radius of a rounded finder frame, in modules.
  double frameRadius = 1.5;

  /// Finder ball shape.
  EyeShape ball = EyeShape.circle;

  /// What fills the outline around the code.
  DecorationPattern decoration = DecorationPattern.modules;

  /// Full rings around the code with rings decoration.
  int ringBand = 4;

  /// The colours.
  LabColours colours = LabColours.solid;

  /// Whether a logo sits in the middle.
  bool logo = false;

  /// Applies [change] and tells the listeners.
  void update(void Function(LabModel model) change) {
    change(this);
    notifyListeners();
  }
}
