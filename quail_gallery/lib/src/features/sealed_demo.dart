import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_trust/quail_trust.dart';

const String _secret = 'WIFI:T:WPA;S:Back Office;P:not-for-guests-2027;;';

String _scan(String text) {
  final code = const QrEncoder().encode(text);
  final raster = const QrRenderer().geometry(code).rasterize(4);
  final frame = FrameView(
    pixels: raster.gray,
    width: raster.width,
    height: raster.height,
  );
  return decodeFrame(frame).results.firstOrNull?.text ?? '';
}

Future<(String, List<String>)> _story() async {
  final ana = await QrRecipient.fromSeed(List.generate(32, (i) => 7 * i));
  final ben = await QrRecipient.generate();
  final sealed = await QrSealer(ana.publicKey).seal(_secret);
  final read = _scan(sealed);
  final changed = read.replaceRange(60, 61, read[60] == '0' ? '1' : '0');
  final mine = await ana.open(read);
  return (
    sealed,
    [
      'Ana scans it: ${mine.status.name}, ${mine.payload}',
      'Ben scans it: ${(await ben.open(read)).status.name}',
      'One character changed: ${(await ana.open(changed)).status.name}',
      'Any other scanner shows ${read.length} characters of Base45.',
    ],
  );
}

/// A Wi-Fi password sealed to Ana's key, rendered, read back and opened
/// by Ana, by Ben and after a change.
Widget sealedDemo() => FutureBuilder<(String, List<String>)>(
  future: _story(),
  builder: (_, s) => switch (s.data) {
    (final sealed, final lines) => Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox.square(dimension: 180, child: QuailCode(data: sealed)),
        SizedBox(width: 340, child: Text(lines.join('\n'))),
      ],
    ),
    _ => const SizedBox(height: 180),
  },
);
