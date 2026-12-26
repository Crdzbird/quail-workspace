import 'dart:convert';

const int _mask = 0xFFFFFFFF;

int _mul(int a, int b) =>
    (a * (b & 0xFFFF) + ((a * (b >> 16) & 0xFFFF) << 16)) & _mask;

/// A 32-bit hash of [data] after [salt] (ADR 0066): FNV-1a over the UTF-8
/// bytes of the salt, a zero byte and the data, then the murmur3
/// finalizer, so a change of one character flips about half the bits.
/// Products are split into 16-bit halves, so the hash is the same on the
/// VM and on the web. It is not a cryptographic hash.
int fingerprintHash(String data, {String salt = ''}) {
  var h = 0x811C9DC5;
  for (final byte in [...utf8.encode(salt), 0, ...utf8.encode(data)]) {
    h = _mul(h ^ byte, 0x01000193);
  }
  h ^= h >> 16;
  h = _mul(h, 0x85EBCA6B);
  h ^= h >> 13;
  h = _mul(h, 0xC2B2AE35);
  return h ^ (h >> 16);
}
