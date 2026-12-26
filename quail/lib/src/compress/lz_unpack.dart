import 'package:quail/src/compress/bit_model.dart';
import 'package:quail/src/compress/lz_model.dart';
import 'package:quail/src/compress/range_decoder.dart';

/// The [length] bytes that `lzPack` compressed into [packed] against
/// [dictionary], or null when a match points outside what is decoded.
List<int>? lzUnpack(List<int> packed, List<int> dictionary, int length) {
  final model = LzModel(dictionary);
  final window = [...dictionary];
  final end = dictionary.length + length;
  final coder = RangeDecoder(packed);
  var last = 0;
  while (window.length < end) {
    last = coder.bit(model.match, last);
    if (last == 1) {
      final n = coder.tree(model.length, lengthBits) + minMatch;
      final from = coder.direct((window.length - 1).bitLength);
      if (from >= window.length || window.length + n > end) {
        return null;
      }
      for (var k = 0; k < n; k++) {
        window.add(window[from + k]);
      }
      continue;
    }
    final base = LzModel.literalBase(window.isEmpty ? 0 : window.last);
    window.add(coder.tree(model.literal, 8, base: base));
  }
  return window.sublist(dictionary.length);
}
