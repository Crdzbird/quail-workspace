import 'package:quail/quail.dart';
import 'package:quail_trust/src/copy_pattern.dart';
import 'package:quail_trust/src/qr_copy_code.dart';

QrCode? _encode(String text, int version) {
  try {
    return QrEncoder(
      options: EncodeOptions(ecc: EccLevel.high, minVersion: version),
    ).encode(text);
  } on EncodeException {
    return null;
  }
}

/// [text] as a level H code with a copy detection patch of [box] modules
/// (odd) and [cellsPerModule] cells a module, seeded from [secret], at the
/// smallest version from the payload's own where the logo solver clears
/// the square (ADR 0079); null when no version up to 40 can, or the text
/// does not fit level H.
QrCopyCode? copyLayout(
  String text,
  List<int> secret,
  int box,
  int cellsPerModule,
) {
  final square = QrLogo(
    width: box.toDouble(),
    height: box.toDouble(),
    padding: 0,
    keepAlignment: false,
  );
  for (var v = 1; v <= 40; v++) {
    final code = _encode(text, v);
    if (code == null) return null;
    final fit = solveLogo(code, square);
    if (code.version != v || !fit.fits) {
      continue;
    }
    final side = box * cellsPerModule;
    return QrCopyCode(
      code: code,
      hidden: fit.hidden,
      box: box,
      cellsPerModule: cellsPerModule,
      pattern: copyPattern(secret, text, side * side),
    );
  }
  return null;
}
