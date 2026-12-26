import 'package:quail/src/compress/bit_model.dart';
import 'package:quail/src/compress/lz_model.dart';
import 'package:quail/src/compress/range_encoder.dart';

const int _maxMatch = minMatch + (1 << lengthBits) - 1;

(int, int) _longest(List<int> window, int at) {
  final limit = _maxMatch < window.length - at ? _maxMatch : window.length - at;
  var best = (0, 0);
  for (var from = 0; from < at; from++) {
    var n = 0;
    while (n < limit && window[from + n] == window[at + n]) {
      n++;
    }
    best = n > best.$2 ? (from, n) : best;
  }
  return best;
}

/// [data] compressed against [dictionary] (ADR 0068): LZ77 matches into
/// the dictionary and the data before them, put off by a byte when the
/// next match is longer, otherwise literals, all range coded with
/// probabilities primed on the dictionary.
List<int> lzPack(List<int> data, List<int> dictionary) {
  final model = LzModel(dictionary);
  final window = [...dictionary, ...data];
  final coder = RangeEncoder();
  var last = 0;
  for (var at = dictionary.length; at < window.length;) {
    final (from, length) = _longest(window, at);
    final next = at + 1 < window.length ? _longest(window, at + 1).$2 : 0;
    final matched = length >= minMatch && next <= length ? 1 : 0;
    coder.bit(model.match, last, matched);
    last = matched;
    if (matched == 1) {
      coder
        ..tree(model.length, lengthBits, length - minMatch)
        ..direct(from, (at - 1).bitLength);
      at += length;
      continue;
    }
    final base = LzModel.literalBase(at == 0 ? 0 : window[at - 1]);
    coder.tree(model.literal, 8, window[at], base: base);
    at++;
  }
  return coder.finish();
}
