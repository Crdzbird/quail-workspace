import 'dart:typed_data';

import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/watermark/crc16.dart';
import 'package:quail/src/watermark/qr_watermark.dart';
import 'package:quail/src/watermark/watermark_slots.dart';

/// Dark data modules that must carry each bit of a watermark.
const int watermarkRepeats = 5;

/// The most bytes [code] can hide (ADR 0078): every bit of the message
/// and its CRC-16 must fall on at least [watermarkRepeats] dark data
/// modules. 0 when not even one byte fits.
int watermarkCapacity(QrCode code) {
  final dark = [
    for (final (i, (x, y, _)) in watermarkSlots(code.version).indexed)
      if (code.isDark(x, y)) i,
  ];
  bool fits(int bytes) {
    final counts = List.filled(8 * bytes + 16, 0);
    for (final i in dark) {
      counts[i % counts.length]++;
    }
    return counts.every((c) => c >= watermarkRepeats);
  }

  var n = 0;
  while (fits(n + 1)) {
    n++;
  }
  return n;
}

/// [code] with [message] hidden in its module shapes (ADR 0078): the
/// message and its CRC-16 are spread over the data modules, bit i on
/// every slot i modulo their length, whitened, and each dark data module
/// gets the notch pair of its bit, [notch] of a module wide. Throws an
/// [ArgumentError] when [message] is empty or longer than
/// `watermarkCapacity` allows.
QrWatermark watermarkCode(
  QrCode code,
  List<int> message, {
  double notch = 0.2,
}) {
  if (message.isEmpty || message.length > watermarkCapacity(code)) {
    throw ArgumentError.value(message.length, 'message', 'does not fit');
  }
  final bits = watermarkBits(message, crc16(message));
  final notches = Uint8List(code.size * code.size);
  for (final (i, (x, y, w)) in watermarkSlots(code.version).indexed) {
    notches[y * code.size + x] = 1 + (bits[i % bits.length] ^ w);
  }
  return QrWatermark(code: code, notches: notches, notch: notch);
}
