import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/nested/nested_painter.dart';
import 'package:quail_flutter/src/nested/quail_nested_code.dart';

/// State of [QuailNestedCode]: nests the codes once per input.
final class QuailNestedCodeState extends State<QuailNestedCode> {
  late QrNestedCode _code = _build();

  QrNestedCode _build() =>
      nestCodes(widget.outer, widget.inner, minShare: widget.minShare);

  @override
  void didUpdateWidget(QuailNestedCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.outer != widget.outer ||
        oldWidget.inner != widget.inner ||
        oldWidget.minShare != widget.minShare) {
      _code = _build();
    }
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(
      painter: NestedPainter(_code, 4, widget.foreground, widget.background),
    ),
  );
}
