import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

final String _text = List.generate(
  24,
  (i) => 'Part of a long recipe, step ${i + 1}: stir, taste, and wait.',
).join('\n');

final List<QrCode> _codes = splitCodes(_text, maxVersion: 8);

String _readAll() {
  final assembler = QrSplitAssembler();
  String? whole;
  for (final code in _codes.reversed) {
    final raster = const QrRenderer().geometry(code).rasterize(4);
    final frame = FrameView(
      pixels: raster.gray,
      width: raster.width,
      height: raster.height,
    );
    for (final r in decodeFrame(frame).results) {
      whole = assembler.add(r) ?? whole;
    }
  }
  return whole == _text
      ? 'read backwards and joined: ${_text.length} characters, identical'
      : 'not joined';
}

/// A long text over several linked codes, read back in reverse order.
Widget splitDemo() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in _codes)
          SizedBox.square(dimension: 110, child: QuailSymbol(code: c)),
      ],
    ),
    const SizedBox(height: 8),
    Text('${_codes.length} codes; ${_readAll()}'),
  ],
);
