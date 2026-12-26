import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/xray/xray_colors.dart';

/// Paints an X-ray of a code (ADR 0088): every module in the colour of
/// its part or codeword block, darkened where the module is dark, with
/// the codeword placement order as a line and the mask as dots.
final class XrayPainter extends CustomPainter {
  /// Paints [xray].
  const factory(QrXray xray, {bool showOrder, bool showMask}) = XrayPainter._;

  const new _(this.xray, {this.showOrder = true, this.showMask = false});

  /// The X-ray.
  final QrXray xray;

  /// Whether to draw the codeword placement order.
  final bool showOrder;

  /// Whether to dot the modules the mask inverted.
  final bool showMask;

  Color _base(int x, int y) {
    final part = xray.partAt(x, y);
    final block = xray.blockAt(x, y);
    if (block < 0) {
      return xrayColor(part);
    }
    final ecc = part == QrXrayPart.errorCorrection;
    return codewordColor(block, xray.blockCount, ecc: ecc);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = xray.size;
    final k = size.shortestSide / n;
    final paint = Paint();
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final dark = xray.code.isDark(x, y);
        paint.color = xrayShade(_base(x, y), dark: dark);
        canvas.drawRect(Rect.fromLTWH(x * k, y * k, k + 0.5, k + 0.5), paint);
        if (showMask && xray.maskedAt(x, y)) {
          paint.color = dark
              ? const Color(0xFFFFFFFF)
              : const Color(0xFF000000);
          canvas.drawCircle(Offset((x + 0.5) * k, (y + 0.5) * k), k / 8, paint);
        }
      }
    }
    if (!showOrder) {
      return;
    }
    final path = Path();
    for (var i = 0; i < xray.totalCodewords; i++) {
      final c = xray.codewordCentre(i);
      i == 0 ? path.moveTo(c.x * k, c.y * k) : path.lineTo(c.x * k, c.y * k);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xCC000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = k / 6,
    );
  }

  @override
  bool shouldRepaint(XrayPainter oldDelegate) =>
      oldDelegate.xray != xray ||
      oldDelegate.showOrder != showOrder ||
      oldDelegate.showMask != showMask;
}
