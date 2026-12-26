import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/tiling/qr_tile_pattern.dart';
import 'package:quail/src/tiling/qr_tiling.dart';

/// A seamless pattern of [payloads] (ADR 0091): one code each, all at
/// [ecc] and at the smallest version that holds the longest, so the tiles
/// match; columns of tiles take them in turn. [tiling] says how rows
/// line up, [quietZone] and [gap] size the margin and the decorated band
/// in modules, and [decor] is the band's brightness.
QrTilePattern tilePattern(
  List<String> payloads, {
  QrTiling tiling = QrTiling.square,
  EccLevel ecc = EccLevel.medium,
  int quietZone = 2,
  int gap = 4,
  int decor = 150,
}) {
  if (payloads.isEmpty) {
    throw ArgumentError.value(payloads, 'payloads', 'must not be empty');
  }
  final plain = QrEncoder(options: EncodeOptions(ecc: ecc, boostEcc: false));
  final version = payloads
      .map((t) => plain.encode(t).version)
      .reduce((a, b) => a > b ? a : b);
  final same = QrEncoder(
    options: EncodeOptions(
      ecc: ecc,
      minVersion: version,
      maxVersion: version,
      boostEcc: false,
    ),
  );
  return QrTilePattern(
    codes: [for (final t in payloads) same.encode(t)],
    tiling: tiling,
    quietZone: quietZone,
    gap: gap,
    decor: decor,
  );
}
