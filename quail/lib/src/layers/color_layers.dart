import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/layers/qr_color_layers.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';

/// [first], [second] and [third] as one colour-layered code (ADR 0077):
/// three codes at [ecc], all at the smallest version that holds the
/// largest, the first in luma and the others in chroma.
QrColorLayers colorLayers(
  String first,
  String second,
  String third, {
  EccLevel ecc = EccLevel.medium,
}) {
  final texts = [first, second, third];
  final plain = QrEncoder(options: EncodeOptions(ecc: ecc, boostEcc: false));
  final version = texts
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
  return QrColorLayers([for (final t in texts) same.encode(t)]);
}
