import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/control_glyph.dart';
import 'package:quail_flutter/src/scanner/glyph_painter.dart';

/// A round 56 dp scanner button with a [glyph] or a [text] label and a
/// screen-reader [label] (ADR 0020: targets of at least 48 dp).
final class ControlButton extends StatelessWidget {
  /// Creates a button.
  const factory({
    required String label,
    required VoidCallback onPressed,
    ControlGlyph? glyph,
    String? text,
    Key? key,
  }) = ControlButton._;

  const new _({
    required this.label,
    required this.onPressed,
    this.glyph,
    this.text,
    super.key,
  });

  /// What screen readers announce.
  final String label;

  /// Called on tap.
  final VoidCallback onPressed;

  /// The picture, if any.
  final ControlGlyph? glyph;

  /// The text, if any.
  final String? text;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    final g = glyph;
    final t = text;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const ShapeDecoration(
            color: Color(0x66000000),
            shape: StadiumBorder(),
          ),
          alignment: Alignment.center,
          child: g != null
              ? CustomPaint(
                  size: const Size.square(24),
                  painter: GlyphPainter(g, white),
                )
              : Text(t ?? label, style: const TextStyle(color: white)),
        ),
      ),
    );
  }
}
