import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/craft_demo.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';

const String _text = 'https://example.com/craft';

/// State of [CraftDemo].
final class CraftDemoState extends State<CraftDemo> {
  final QrCode _code = const QrEncoder().encode(_text);
  late final QrBrickPlan _plan = brickPlan(_code);
  late final QrStitchChart _chart = stitchChart(_code);
  late final Map<String, QrRaster> _views = {
    'Bricks': brickPreview(_plan, pixelsPerStud: 6),
    'Cross-stitch': stitchPreview(_chart, pixelsPerCell: 6),
    'Blocks': blockPreview(_code, pixelsPerBlock: 6),
  };
  String? _reads;

  String _readView(QrRaster r) =>
      decodeFrame(
        FrameView(pixels: r.gray, width: r.width, height: r.height),
        pipeline: QrReadPipeline.styled,
      ).results.firstOrNull?.text ??
      'no read';

  void _read() => setState(
    () => _reads = [
      for (final MapEntry(:key, :value) in _views.entries)
        '$key: ${_readView(value)}',
    ].join('\n'),
  );

  @override
  Widget build(BuildContext context) {
    final cm = (_chart.sideMm / 10).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final MapEntry(:key, :value) in _views.entries)
              Column(
                children: [
                  CustomPaint(
                    size: const Size.square(150),
                    painter: GrayPainter(
                      FrameView(
                        pixels: value.gray,
                        width: value.width,
                        height: value.height,
                      ),
                      step: 2,
                    ),
                  ),
                  Text(key),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${_plan.parts.length} plates on a ${_plan.side} by ${_plan.side} '
          'baseplate instead of ${_plan.side * _plan.side} single studs; '
          '${_chart.stitches} stitches, $cm cm square on 14-count fabric, '
          '${_chart.threadMetres.toStringAsFixed(1)} m of floss',
        ),
        switch (_reads) {
          final r? => Text(r),
          null => TextButton(
            onPressed: _read,
            child: const Text('Read the built plans'),
          ),
        },
      ],
    );
  }
}
