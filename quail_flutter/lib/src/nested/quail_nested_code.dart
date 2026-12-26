import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/nested/quail_nested_code_state.dart';

/// A code of [inner] inside a code of [outer] (ADR 0071): phones read the
/// outer link from far away and the inner link up close. The outer code is
/// level H with its centre cleared through the logo solver.
final class QuailNestedCode extends StatefulWidget {
  /// Creates the code.
  const factory({
    required String outer,
    required String inner,
    QrBrush foreground,
    QrBrush background,
    double minShare,
    Key? key,
  }) = QuailNestedCode._;

  const new _({
    required this.outer,
    required this.inner,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    this.minShare = 0.2,
    super.key,
  });

  /// The text of the big code, read from far away.
  final String outer;

  /// The text of the small code, read up close.
  final String inner;

  /// Brush of dark modules.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  /// Smallest share of the outer code's width the inner square takes,
  /// which picks the outer version (see `nestCodes`).
  final double minShare;

  @override
  State<QuailNestedCode> createState() => QuailNestedCodeState();
}
