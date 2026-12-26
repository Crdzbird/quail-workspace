import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reference/eci_policy.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:quail/src/reference/segment_factory.dart';

QrCode? _attempt(QrCode Function() encode) {
  try {
    return encode();
  } on EncodeException {
    return null;
  }
}

/// The encodings of [read]'s payload at exactly its version, level and
/// mask: quail's optimal segments with each ECI policy, one byte segment,
/// and one byte segment after an ECI 26 (UTF-8) header, as other encoders
/// often write, each distinct matrix once. Encodings that do not fit are
/// left out.
List<QrCode> restoreCandidates(QrReadResult read) {
  final info = read.info;
  final (version, ecc, mask) = (info.version, info.ecc, info.mask);
  if (version == null || ecc == null || mask == null) {
    return const [];
  }
  EncodeOptions options(EciPolicy eci) => EncodeOptions(
    ecc: ecc,
    minVersion: version,
    maxVersion: version,
    mask: mask,
    boostEcc: false,
    eci: eci,
  );
  final text = read.textValid ? read.text : null;
  final bytes = read.rawBytes;
  final plain = options(EciPolicy.auto);
  final codes = [
    if (text != null)
      for (final eci in EciPolicy.values)
        _attempt(() => encodeText(text, options(eci))),
    _attempt(() => encodeSegments([makeBytes(bytes)], plain)),
    _attempt(() => encodeSegments([makeEci(26), makeBytes(bytes)], plain)),
  ];
  return [
    ...{...codes.nonNulls},
  ];
}
