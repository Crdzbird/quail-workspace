import 'dart:typed_data';

/// Widths in bits of the Matter setup payload fields, in order: version,
/// vendor id, product id, commissioning flow, discovery, discriminator,
/// passcode and padding (Matter Core 5.1.3).
const List<int> matterFieldBits = [3, 16, 16, 2, 8, 12, 27, 4];

/// [values] packed least significant bit first into 11 bytes.
Uint8List packMatter(List<int> values) {
  final out = Uint8List(11);
  var bit = 0;
  for (var f = 0; f < matterFieldBits.length; f++) {
    for (var b = 0; b < matterFieldBits[f]; b++, bit++) {
      if ((values[f] >> b) & 1 == 1) {
        out[bit >> 3] |= 1 << (bit & 7);
      }
    }
  }
  return out;
}

/// The field values packed in the first 11 of [bytes].
List<int> unpackMatter(Uint8List bytes) {
  final values = <int>[];
  var bit = 0;
  for (final width in matterFieldBits) {
    var v = 0;
    for (var b = 0; b < width; b++, bit++) {
      v |= ((bytes[bit >> 3] >> (bit & 7)) & 1) << b;
    }
    values.add(v);
  }
  return values;
}
