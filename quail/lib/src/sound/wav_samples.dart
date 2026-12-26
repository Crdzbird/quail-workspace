import 'dart:typed_data';

/// The samples of a 16-bit PCM WAV file, channels mixed to mono, from -1
/// to 1, with its sample rate (ADR 0090): for recordings saved as WAV
/// before `readSoundTwin`. Throws a [FormatException] for other files.
({Float32List samples, int sampleRate}) wavSamples(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  if (bytes.length < 12 ||
      d.getUint32(0) != 0x52494646 ||
      d.getUint32(8) != 0x57415645) {
    throw const FormatException('Not a WAV file.');
  }
  var (channels, rate, bits, at) = (0, 0, 0, 12);
  while (at + 8 <= bytes.length) {
    final id = d.getUint32(at);
    final size = d.getUint32(at + 4, Endian.little);
    if (id == 0x666D7420) {
      channels = d.getUint16(at + 10, Endian.little);
      rate = d.getUint32(at + 12, Endian.little);
      bits = d.getUint16(at + 22, Endian.little);
    }
    if (id == 0x64617461 && bits == 16 && channels > 0) {
      final frames =
          (size < bytes.length - at - 8 ? size : bytes.length - at - 8) ~/
          (2 * channels);
      final out = Float32List(frames);
      for (var i = 0; i < frames; i++) {
        var sum = 0;
        for (var c = 0; c < channels; c++) {
          sum += d.getInt16(at + 8 + 2 * (i * channels + c), Endian.little);
        }
        out[i] = sum / channels / 32768;
      }
      return (samples: out, sampleRate: rate);
    }
    at += 8 + size + (size & 1);
  }
  throw const FormatException('No 16-bit PCM data in the WAV file.');
}
