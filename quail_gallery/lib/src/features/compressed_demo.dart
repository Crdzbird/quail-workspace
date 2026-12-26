import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const String _link = 'HTTPS://Q.EXAMPLE/';

final List<String> _samples = [
  [
    'BEGIN:VCARD',
    'VERSION:3.0',
    'N:Quail;Ada;;;',
    'FN:Ada Quail',
    'ORG:Quail Labs',
    'TEL;TYPE=CELL:+34 600 123 456',
    'EMAIL;TYPE=INTERNET:ada@quail.example',
    'END:VCARD',
  ].join('\r\n'),
  jsonEncode({
    'id': 'T-20391',
    'type': 'ticket',
    'name': 'Ada Quail',
    'seat': 'B12',
    'status': 'active',
  }),
];

String _readBack(QrCompression c) {
  final raster = const QrRenderer().geometry(c.after).rasterize(4);
  final frame = FrameView(
    pixels: raster.gray,
    width: raster.width,
    height: raster.height,
  );
  final text = decodeFrame(frame).results.firstOrNull?.text ?? '';
  final content = ContentRegistry.standard().parse(text);
  return expandPayload(text) == c.original
      ? 'read back by quail: ${content.runtimeType}, identical'
      : 'not read back';
}

Widget _sample(String text) {
  final c = compressCode(text, link: _link);
  Widget code(String label, QrCode symbol) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(dimension: 150, child: QuailSymbol(code: symbol)),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );
  return Wrap(
    spacing: 16,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      code('plain: version ${c.before.version}', c.before),
      code('compressed: version ${c.after.version}', c.after),
      SizedBox(
        width: 320,
        child: Text(
          '${c.original.length} characters became ${c.payload.length} '
          'with the ${c.dictionary.name} dictionary; other scanners open '
          '$_link with the data. ${_readBack(c)}.',
        ),
      ),
    ],
  );
}

/// A contact and a JSON ticket, plain and compressed, each compressed
/// code rendered and read back.
Widget compressedDemo() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final text in _samples) ...[_sample(text), const SizedBox(height: 16)],
  ],
);
