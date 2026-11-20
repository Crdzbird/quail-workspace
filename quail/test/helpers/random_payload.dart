import 'dart:convert';
import 'dart:io';
import 'dart:math';

const String _alphanumeric = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';

const List<(int, int)> _ranges = [
  (0x20, 0x7E),
  (0xA0, 0x24F),
  (0x3040, 0x30FF),
  (0x4E00, 0x9FFF),
  (0xAC00, 0xD7A3),
  (0x1F300, 0x1FAFF),
];

/// Payload families shared with the C++ tests.
enum PayloadKind { numeric, alphanumeric, ascii, mixed, unicode, binary }

/// A random payload of [kind] with [length] characters (bytes for binary).
List<int> randomPayload(Random rng, PayloadKind kind, int length) {
  if (kind == PayloadKind.binary) {
    return [for (var i = 0; i < length; i++) rng.nextInt(256)];
  }
  final buffer = StringBuffer();
  for (var i = 0; i < length; i++) {
    final (low, high) = _ranges[rng.nextInt(_ranges.length)];
    final code = switch (kind) {
      PayloadKind.numeric => 0x30 + rng.nextInt(10),
      PayloadKind.alphanumeric => _alphanumeric.codeUnitAt(rng.nextInt(45)),
      PayloadKind.unicode => low + rng.nextInt(high - low + 1),
      _ => 0x20 + rng.nextInt(95),
    };
    buffer.writeCharCode(code);
  }
  return utf8.encode(buffer.toString());
}

/// QUAIL_ITERATIONS when set, otherwise [fallback].
int iterations(int fallback) =>
    const bool.fromEnvironment('dart.library.js_interop')
    ? fallback
    : int.tryParse(Platform.environment['QUAIL_ITERATIONS'] ?? '') ?? fallback;
