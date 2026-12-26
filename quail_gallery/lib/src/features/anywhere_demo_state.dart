import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/anywhere_demo.dart';
import 'package:quail_web/quail_web.dart';

/// State of [AnywhereDemo].
final class AnywhereDemoState extends State<AnywhereDemo> {
  StreamSubscription<Uint8List>? _images;
  String _last = kIsWeb
      ? 'Paste or drop an image of a code anywhere on this page.'
      : 'Read the sample image, or pass any image bytes to scanImage.';

  @override
  void initState() {
    super.initState();
    _images = QuailWeb.pageImages().listen((b) => unawaited(_read(b)));
  }

  Future<void> _read(Uint8List bytes) async {
    final frame = await scanImage(bytes);
    final texts = [for (final r in frame.results) r.text ?? 'binary'];
    if (mounted) {
      setState(
        () => _last = texts.isEmpty ? 'No code found.' : texts.join('\n'),
      );
    }
  }

  Future<void> _sample() async => await _read(
    await codePng(const QuailCode(data: 'https://pub.dev/packages/quail')),
  );

  @override
  void dispose() {
    unawaited(_images?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OutlinedButton(
        onPressed: () => unawaited(_sample()),
        child: const Text('Read a sample image'),
      ),
      const SizedBox(height: 8),
      SelectableText(_last),
    ],
  );
}
