import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/watermark_demo.dart';

const String _text = 'https://pub.dev/packages/quail';

/// State of [WatermarkDemo].
final class WatermarkDemoState extends State<WatermarkDemo> {
  final QrWatermark _mark = watermarkCode(
    const QrEncoder(options: EncodeOptions(minVersion: 6, maxVersion: 6))
        .encode(_text),
    utf8.encode('quail'),
  );
  String? _result;

  void _read() {
    final r = _mark.rasterize(8);
    final photo = FrameView(pixels: r.gray, width: r.width, height: r.width);
    final code = decodeFrame(photo).results.firstOrNull;
    final hidden = readWatermark(photo);
    final mark = hidden == null ? 'none' : '"${utf8.decode(hidden)}"';
    setState(
      () => _result =
          'any scanner reads: ${code?.text}\n'
          'quail also finds the watermark $mark; up to '
          '${watermarkCapacity(_mark.code)} bytes fit in this code',
    );
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      SizedBox.square(
        dimension: 220,
        child: QuailWatermarkCode(watermark: _mark),
      ),
      SizedBox(
        width: 320,
        child: switch (_result) {
          final r? => Text(r),
          null => TextButton(
            onPressed: _read,
            child: const Text('Read the hidden watermark'),
          ),
        },
      ),
    ],
  );
}
