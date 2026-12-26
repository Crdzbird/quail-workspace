import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';
import 'package:quail_gallery/src/features/tiling_demo.dart';

/// State of [TilingDemo].
final class TilingDemoState extends State<TilingDemo> {
  final QrTilePattern _pattern = tilePattern([
    'https://example.com/tile/1',
    'https://example.com/tile/2',
    'https://example.com/tile/3',
  ], tiling: QrTiling.brick);
  late final QrRaster _view = tileRaster(
    _pattern,
    width: 300,
    height: 300,
    scale: 2,
  );
  String? _result;

  void _crops() {
    final random = Random(1);
    final side = (2.5 * _pattern.tile).round() * 3;
    final seen = <String, int>{};
    for (var i = 0; i < 10; i++) {
      final crop = tileRaster(
        _pattern,
        width: side,
        height: side,
        scale: 3,
        angle: random.nextDouble() * 2 * pi,
        originX: random.nextDouble() * _pattern.periodWidth,
        originY: random.nextDouble() * _pattern.periodHeight,
      );
      final text = decodeFrame(
        FrameView(pixels: crop.gray, width: side, height: side),
      ).results.where((r) => r.isValid).firstOrNull?.text;
      seen[text ?? 'none'] = (seen[text ?? 'none'] ?? 0) + 1;
    }
    setState(
      () => _result = [
        '10 turned crops 2.5 tiles across:',
        for (final MapEntry(:key, :value) in seen.entries) '$key: $value',
      ].join('\n'),
    );
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CustomPaint(
        size: const Size.square(220),
        painter: GrayPainter(
          FrameView(pixels: _view.gray, width: 300, height: 300),
          step: 2,
        ),
      ),
      SizedBox(
        width: 300,
        child: switch (_result) {
          final r? => Text(r),
          null => TextButton(
            onPressed: _crops,
            child: const Text('Read random crops'),
          ),
        },
      ),
    ],
  );
}
