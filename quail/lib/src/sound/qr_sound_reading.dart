import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';

/// What `readSoundTwin` heard in a recording (ADR 0090).
@immutable
final class QrSoundReading {
  /// Creates a reading.
  const factory({
    required Uint8List bytes,
    required double speed,
    required int corrected,
  }) = QrSoundReading._;

  const new _({
    required this.bytes,
    required this.speed,
    required this.corrected,
  });

  /// The payload.
  final Uint8List bytes;

  /// How fast the sound was played against its sample rate, measured
  /// from the pilot's pitch: 1.03 is 3% fast.
  final double speed;

  /// Bytes that Reed-Solomon corrected.
  final int corrected;

  /// The payload as UTF-8 text, malformed sequences replaced.
  String get text => utf8.decode(bytes, allowMalformed: true);
}
