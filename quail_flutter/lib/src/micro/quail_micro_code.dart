import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/micro/micro_painter.dart';

/// A Micro QR code of [data] (ADR 0063), the smallest of M1 to M4 that
/// holds it, for tiny labels; a quiet zone of 2 modules, as the standard
/// asks.
final class QuailMicroCode extends StatelessWidget {
  /// Creates the code.
  const factory({
    required String data,
    EccLevel? ecc,
    QrBrush foreground,
    QrBrush background,
    Key? key,
  }) = QuailMicroCode._;

  const new _({
    required this.data,
    this.ecc,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    super.key,
  });

  /// The text: digits, the alphanumeric set or ISO/IEC 8859-1 bytes.
  final String data;

  /// Error correction level, or null for the smallest symbol.
  final EccLevel? ecc;

  /// Brush of dark modules.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(
      painter: MicroPainter(
        encodeMicro(data, ecc: ecc),
        2,
        foreground,
        background,
      ),
    ),
  );
}
