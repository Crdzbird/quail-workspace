import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gif_demo.dart';

/// State of [GifDemo].
final class GifDemoState extends State<GifDemo> {
  QrMotionGif? _gif;

  Future<void> _record() async {
    final gif = await codeGif(
      QuailCode(
        data: 'https://pub.dev/packages/quail',
        style: QrPresets.named('dots midnight').style,
        brushes: QrPresets.named('dots midnight').brushes,
        motion: const QuailMotion(effect: QrModuleEffect.ripple),
      ),
    );
    if (mounted) {
      setState(() => _gif = gif);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gif = _gif;
    if (gif == null) {
      return OutlinedButton(
        onPressed: () => unawaited(_record()),
        child: const Text('Record the reveal as a GIF'),
      );
    }
    return Row(
      children: [
        Image.memory(gif.bytes, width: 180, height: 180),
        const SizedBox(width: 16),
        Text(
          '${(gif.bytes.length / 1024).toStringAsFixed(0)} KB, '
          '${gif.reads.length} frames, scans from frame '
          '${(gif.readableFrom ?? -1) + 1}',
        ),
      ],
    );
  }
}
