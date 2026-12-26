import 'package:quail/src/gf/rs_correct.dart';
import 'package:quail/src/sound/find_pilot.dart';
import 'package:quail/src/sound/qr_sound_reading.dart';
import 'package:quail/src/sound/sound_plan.dart';
import 'package:quail/src/sound/sound_symbols.dart';
import 'package:quail/src/sound/stretch.dart';
import 'package:quail/src/watermark/crc16.dart';

/// Reads the sound twin in [samples], a mono recording from -1 to 1 at
/// [sampleRate] (ADR 0090): finds the pilot anywhere in the recording,
/// measures the playback speed from its pitch and undoes it, locks the
/// symbol timing on the sync bytes, then reads and corrects the header
/// and the payload. Returns null when no sound twin is heard, too many
/// symbols are wrong or the CRC-16 fails.
QrSoundReading? readSoundTwin(List<double> samples, {int sampleRate = 44100}) {
  final fs = sampleRate;
  final pilot = findPilot(samples, fs);
  if (pilot == null) {
    return null;
  }
  final y = stretch(samples, 1 / pilot.speed);
  final expected =
      (pilot.start * pilot.speed).round() + (pilotSeconds * fs).round();
  final sync = findSync(y, expected, fs);
  if (sync == null) {
    return null;
  }
  final symbol = (symbolSeconds * fs).round();
  var next = syncBytes.length;
  List<int> take(int n) => [
    for (var k = 0; k < n; k++, next++)
      readSymbol(y, sync + next * symbol, next, fs),
  ];
  final head = rsCorrect(take(2 + headerParity), headerParity);
  final (length, parity) = head == null ? (0, 0) : (head.$1[0], head.$1[1]);
  if (length < 1 || parity < 2 || parity.isOdd || length + 2 + parity > 255) {
    return null;
  }
  final body = rsCorrect(take(length + 2 + parity), parity);
  final b = body?.$1;
  if (b == null ||
      crc16(b.sublist(0, length)) != (b[length] << 8 | b[length + 1])) {
    return null;
  }
  return QrSoundReading(
    bytes: b.sublist(0, length),
    speed: pilot.speed,
    corrected: head!.$2 + body!.$2,
  );
}
