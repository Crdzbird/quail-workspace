import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/xray/xray_legend.dart';
import 'package:quail_flutter/src/xray/xray_painter.dart';

/// An annotated picture of [code]'s structure with a legend (ADR 0088):
/// finder, separator, timing and alignment patterns, format and version
/// information, data and error correction codewords coloured by block,
/// their placement order as a line ([showOrder]) and the modules the mask
/// inverted as dots ([showMask]).
final class QuailXray extends StatelessWidget {
  /// Creates the view.
  const factory({
    required QrCode code,
    bool showOrder,
    bool showMask,
    Key? key,
  }) = QuailXray._;

  const new _({
    required this.code,
    this.showOrder = true,
    this.showMask = false,
    super.key,
  });

  /// The code to X-ray.
  final QrCode code;

  /// Whether to draw the codeword placement order.
  final bool showOrder;

  /// Whether to dot the modules the mask inverted.
  final bool showMask;

  @override
  Widget build(BuildContext context) {
    final xray = QrXray.of(code);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: XrayPainter(
              xray,
              showOrder: showOrder,
              showMask: showMask,
            ),
          ),
        ),
        const SizedBox(height: 8),
        xrayLegend(xray),
      ],
    );
  }
}
