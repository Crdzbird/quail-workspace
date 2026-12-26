import 'dart:typed_data';

import 'package:quail/src/micro/micro_data.dart';
import 'package:quail/src/micro/micro_matrix.dart';
import 'package:quail/src/micro/micro_tables.dart';
import 'package:quail/src/micro/qr_micro_code.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/reed_solomon.dart';

List<bool> _codewordBits(List<int> data, List<int> ecc, {required bool half}) =>
    [
      for (var i = 0; i < data.length; i++)
        for (var b = half && i == data.length - 1 ? 3 : 7; b >= 0; b--)
          (data[i] >> b) & 1 == 1,
      for (final c in ecc)
        for (var b = 7; b >= 0; b--) (c >> b) & 1 == 1,
    ];

QrMicroCode? _build(String text, MicroSpec s, MicroMode mode) {
  final bits = microBits(text, mode, s.version);
  final half = s.version.isOdd;
  final full = s.data - (half ? 1 : 0);
  if (bits == null || bits.length > full * 8) {
    return null;
  }
  final room = full * 8 - bits.length;
  bits
    ..append(0, room < 2 * s.version + 1 ? room : 2 * s.version + 1)
    ..append(0, (8 - bits.length % 8) % 8);
  final data = [
    for (var i = 0; i < bits.length; i += 8)
      bits.bits.sublist(i, i + 8).fold(0, (v, b) => v << 1 | (b ? 1 : 0)),
  ];
  for (var pad = 0xEC; data.length < full; pad ^= 0xEC ^ 0x11) {
    data.add(pad);
  }
  if (half) {
    data.add(0);
  }
  final ecc = remainder(data, generatorPolynomial(s.correction));
  final stream = _codewordBits(data, ecc, half: half);
  final n = 2 * s.version + 9;
  var best = (score: -1, mask: 0, modules: Uint8List(0));
  for (var mask = 0; mask < 4; mask++) {
    final (dark, function) = microFunction(n);
    placeMicro(dark, function, n, stream, mask);
    placeFormat(dark, n, s.number, mask);
    final score = microMaskScore(dark, n);
    if (score > best.score) {
      best = (score: score, mask: mask, modules: dark);
    }
  }
  return QrMicroCode(
    version: s.version,
    ecc: s.ecc,
    mask: best.mask,
    modules: best.modules,
  );
}

/// Encodes [text] as the smallest Micro QR symbol that holds it (ADR 0063),
/// at [ecc] when given (M1 counts as low). Numeric, alphanumeric or
/// ISO/IEC 8859-1 byte mode; data stays in whole codewords, so the 4 bit
/// codeword of M1 and M3 is always 0000. Throws an [EncodeException] when
/// no Micro QR symbol fits.
QrMicroCode encodeMicro(String text, {EccLevel? ecc}) {
  final mode = microModeOf(text);
  if (text.isEmpty) {
    throw const EncodeException(EncodeErrorCode.emptyPayload);
  }
  for (final s in microSpecs) {
    final fits = ecc == null || s.ecc == ecc;
    final code = fits && mode != null ? _build(text, s, mode) : null;
    if (code != null) {
      return code;
    }
  }
  throw const EncodeException(EncodeErrorCode.capacityExceeded);
}
