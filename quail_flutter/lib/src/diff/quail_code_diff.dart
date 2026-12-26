import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/diff/diff_painter.dart';

/// [code] with the modules in [changed] highlighted (ADR 0089): the
/// changes of a `QrCodeDiff` drawn on its later code, or the mismatches
/// of a `QrProofCheck` drawn on the expected code. Highlighted modules
/// that are dark show in [dark], light ones in [light].
final class QuailCodeDiff extends StatelessWidget {
  /// Creates the view.
  const factory({
    required QrCode code,
    required List<({int x, int y})> changed,
    Color dark,
    Color light,
    int quietZone,
    Key? key,
  }) = QuailCodeDiff._;

  const new _({
    required this.code,
    required this.changed,
    this.dark = const Color(0xFFC62828),
    this.light = const Color(0xFFFFAB91),
    this.quietZone = 2,
    super.key,
  });

  /// The code to draw.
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
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(
      painter: DiffPainter(
        code,
        changed,
        dark: dark,
        light: light,
        quietZone: quietZone,
      ),
    ),
  );
}
