import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

/// [cells] noise cells for the copy detection patch of [text] (ADR 0079),
/// 1 dark: the bits of HMAC-SHA256 of [secret] over the text and a block
/// counter, so only the holder of the secret can draw a fresh patch.
Uint8List copyPattern(List<int> secret, String text, int cells) {
  final key = SecretKeyData(secret);
  final message = utf8.encode(text);
  final out = Uint8List(cells);
  const hmac = DartHmac(DartSha256());
  for (var block = 0; block * 256 < cells; block++) {
    final mac = hmac.calculateMacSync(
      [...message, block >> 8, block & 255],
      secretKeyData: key,
      nonce: const [],
    );
    for (var i = 0; i < 256 && block * 256 + i < cells; i++) {
      out[block * 256 + i] = (mac.bytes[i >> 3] >> (i & 7)) & 1;
    }
  }
  return out;
}
