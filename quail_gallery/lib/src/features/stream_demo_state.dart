import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/stream_demo.dart';
import 'package:quail_gallery/src/features/stream_receive.dart';

final Uint8List _file = utf8.encode(
  List.generate(
    30,
    (i) => 'Line ${i + 1} of a small file sent from a screen to a camera.',
  ).join('\n'),
);

/// State of [StreamDemo].
final class StreamDemoState extends State<StreamDemo> {
  final QrDataStream _stream = QrDataStream(_file, streamId: 43);
  bool _sending = false;
  String? _received;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      SizedBox.square(
        dimension: 200,
        child: _sending
            ? QuailDataStream(stream: _stream, framesPerSecond: 6)
            : Center(
                child: OutlinedButton(
                  onPressed: () => setState(() => _sending = true),
                  child: const Text('Send the file'),
                ),
              ),
      ),
      SizedBox(
        width: 320,
        child: switch (_received) {
          final r? => Text(r),
          null => TextButton(
            onPressed: () =>
                setState(() => _received = receiveStream(_stream, _file, 0.3)),
            child: const Text('Simulate a camera, 30% of frames lost'),
          ),
        },
      ),
    ],
  );
}
