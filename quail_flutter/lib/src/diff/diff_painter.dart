import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';

/// Paints a code with some modules highlighted (ADR 0089): plain modules
/// black and white, highlighted ones in [dark] where the module is dark
/// and [light] where it is light, inside a [quietZone] module margin.
final class DiffPainter extends CustomPainter {
  /// Paints [code] with [changed] highlighted.
  const factory(
    QrCode code,
    List<({int x, int y})> changed, {
    required Color dark,
    required Color light,
    int quietZone,
  }) = DiffPainter._;

  const new _(
    this.code,
    this.changed, {
    required this.dark,
    required this.light,
    this.quietZone = 2,
  });

  /// The code.
  final QrCode code;

  /// The modules to highlight.
  final List<({int x, int y})> changed;

  /// Colour of highlighted dark modules.
  final Color dark;

  /// Colour of highlighted light modules.
  final Color light;

  /// Margin in modules.
  final int quietZone;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / (code.size + 2 * quietZone);
    final paint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawRect(Offset.zero & size, paint);
    void cell(int x, int y, Color c) => canvas.drawRect(
      Rect.fromLTWH((x + quietZone) * k, (y + quietZone) * k, k + 0.5, k + 0.5),
      paint..color = c,
    );
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        if (code.isDark(x, y)) {
          cell(x, y, const Color(0xFF000000));
        }
      }
    }
    for (final m in changed) {
      cell(m.x, m.y, code.isDark(m.x, m.y) ? dark : light);
    }
  }

  @override
  bool shouldRepaint(DiffPainter oldDelegate) =>
      oldDelegate.code != code ||
      oldDelegate.changed != changed ||
      oldDelegate.dark != dark ||
      oldDelegate.light != light ||
      oldDelegate.quietZone != quietZone;
}
