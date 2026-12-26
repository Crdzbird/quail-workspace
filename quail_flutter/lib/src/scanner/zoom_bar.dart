import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';
import 'package:quail_flutter/src/scanner/zoom_track.dart';

/// A horizontal zoom track: drag or tap to set [value] between [min] and
/// [max]. Widgets only, no design-system slider.
final class ZoomBar extends StatelessWidget {
  /// Creates the bar.
  const factory({
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    Key? key,
  }) = ZoomBar._;

  const new _({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    super.key,
  });

  /// The zoom factor.
  final double value;

  /// The smallest factor.
  final double min;

  /// The largest factor.
  final double max;

  /// Called with a new factor.
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      void at(double x) =>
          onChanged(min + (max - min) * (x / width).clamp(0, 1));
      final share = (value - min) / (max - min);
      return Semantics(
        slider: true,
        label: ScannerStrings.of(context).zoom,
        value: '${value.toStringAsFixed(1)}x',
        child: GestureDetector(
          onTapDown: (d) => at(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
          child: SizedBox(
            width: width,
            height: 48,
            child: CustomPaint(painter: ZoomTrack(share)),
          ),
        ),
      );
    },
  );
}
