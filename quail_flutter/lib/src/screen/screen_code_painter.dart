import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';

/// Paints one frame of a screen code: a [ground] grey square with the
/// dark modules of [code] in the [dark] grey, inside a [quietZone].
final class ScreenCodePainter extends CustomPainter {
  /// Paints a frame.
  const factory({
    required QrCode code,
    required int ground,
    required int dark,
    required int quietZone,
  }) = ScreenCodePainter._;

  const new _({
    required this.code,
    required this.ground,
    required this.dark,
    required this.quietZone,
  });

  /// The code.
  final QrCode code;

  /// Grey of the ground and light modules.
  final int ground;

  /// Grey of the dark modules in this frame.
  final int dark;

  /// Margin in modules.
  final int quietZone;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.width / (code.size + 2 * quietZone);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.fromARGB(255, ground, ground, ground),
    );
    final path = Path();
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        if (code.isDark(x, y)) {
          path.addRect(
            Rect.fromLTWH((x + quietZone) * m, (y + quietZone) * m, m, m),
          );
        }
      }
    }
    canvas.drawPath(
      path,
      Paint()..color = Color.fromARGB(255, dark, dark, dark),
    );
  }

  @override
  bool shouldRepaint(ScreenCodePainter oldDelegate) =>
      oldDelegate.code != code ||
      oldDelegate.ground != ground ||
      oldDelegate.dark != dark ||
      oldDelegate.quietZone != quietZone;
}
