import 'package:quail/src/reference/reed_solomon.dart';
import 'package:quail/src/sound/sound_plan.dart';
import 'package:quail/src/watermark/crc16.dart';

/// The bytes a sound twin sends for [payload] with [parity] error
/// correction bytes (ADR 0090): a header of the payload length and the
/// parity count with [headerParity] Reed-Solomon bytes of its own, then
/// the payload, its CRC-16 and [parity] Reed-Solomon bytes over both.
List<int> soundFrame(List<int> payload, int parity) {
  final header = [payload.length, parity];
  final crc = crc16(payload);
  final body = [...payload, crc >> 8, crc & 0xFF];
  return [
    ...header,
    ...remainder(header, generatorPolynomial(headerParity)),
    ...body,
    ...remainder(body, generatorPolynomial(parity)),
  ];
}
