import 'package:quail/quail.dart';
import 'package:quail_flutter/src/contrast/contrast_guard.dart';
import 'package:quail_flutter/src/designer/quail_design.dart';
import 'package:quail_flutter/src/display/code_png.dart';
import 'package:quail_flutter/src/scanner/scan_image.dart';

/// What the designer says of a design (ADR 0060): whether the code of
/// a payload reads back from a render, its worst contrast, and whether its
/// style sits inside the safe envelope.
typedef DesignVerdict = ({bool reads, double contrast, bool inside});

/// Checks [design] for [data].
Future<DesignVerdict> designVerdict(QuailDesign design, String data) async {
  final code = design.code(data);
  final symbol = QrEncoder(options: code.encodeOptions).encode(data);
  final inside = QrSafeEnvelope(code: symbol).check(code.style).isEmpty;
  final contrast =
      brushContrast(code.brushes.foreground, code.background.brush)?.ratio ?? 0;
  final read = await scanImage(await codePng(code, size: 480));
  return (
    reads: read.results.any((r) => r.text == data),
    contrast: contrast,
    inside: inside,
  );
}
