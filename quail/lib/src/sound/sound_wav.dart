import 'dart:typed_data';

/// [samples], from -1 to 1, as a mono 16-bit PCM WAV file at
/// [sampleRate] (ADR 0090); samples outside the range are clipped.
Uint8List soundWav(Float32List samples, int sampleRate) {
  final data = samples.length * 2;
  final d = ByteData(44 + data)
    ..setUint32(0, 0x52494646)
    ..setUint32(4, 36 + data, Endian.little)
    ..setUint32(8, 0x57415645)
    ..setUint32(12, 0x666D7420)
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little)
    ..setUint32(36, 0x64617461)
    ..setUint32(40, data, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i] * 32767).round().clamp(-32768, 32767);
    d.setInt16(44 + 2 * i, v, Endian.little);
  }
  return d.buffer.asUint8List();
}
