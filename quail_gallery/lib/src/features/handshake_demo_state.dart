import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/handshake_demo.dart';
import 'package:quail_gallery/src/features/phone_panel.dart';
import 'package:quail_trust/quail_trust.dart';

String _camera(String text) {
  final code = const QrEncoder().encode(text);
  final raster = const QrRenderer().geometry(code).rasterize(4);
  final frame = FrameView(
    pixels: raster.gray,
    width: raster.width,
    height: raster.height,
  );
  return decodeFrame(frame).results.firstOrNull?.text ?? '';
}

/// State of [HandshakeDemo].
final class HandshakeDemoState extends State<HandshakeDemo> {
  QrHandshake? _ana;
  QrHandshake? _ben;
  int _scans = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_restart());
  }

  Future<void> _restart() async {
    final ana = await QrHandshake.start(
      'MECARD:N:Quail,Ana;TEL:+34600123456;;',
    );
    final ben = await QrHandshake.start(
      'MECARD:N:Quail,Ben;TEL:+447700900123;;',
    );
    if (mounted) {
      setState(() {
        _ana = ana;
        _ben = ben;
        _scans = 0;
      });
    }
  }

  Future<void> _next() async {
    final (ana, ben) = (_ana, _ben);
    if (ana == null || ben == null || _busy) {
      return;
    }
    _busy = true;
    final (reader, shown) = _scans.isEven ? (ben, ana) : (ana, ben);
    await reader.scan(_camera(shown.code));
    _busy = false;
    if (mounted) {
      setState(() => _scans++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = _ana?.digits != null && _ana?.digits == _ben?.digits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [phonePanel('Ana', _ana), phonePanel('Ben', _ben)],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton(
              onPressed: () => unawaited(_next()),
              child: Text(_scans.isEven ? 'Ben scans Ana' : 'Ana scans Ben'),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () => unawaited(_restart()),
              child: const Text('Restart'),
            ),
          ],
        ),
        Text(
          match
              ? 'The digits match: no one is in the middle.'
              : '$_scans scans so far; four finish the exchange.',
        ),
      ],
    );
  }
}
