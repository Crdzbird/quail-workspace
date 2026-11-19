/// Multiplies two elements of GF(2^8) with the field polynomial 0x11D.
int gfMultiply(int a, int b) {
  var result = 0;
  for (var bit = 7; bit >= 0; bit--) {
    result = (result << 1 ^ (result >> 7) * 0x11D) & 0x1FF;
    result ^= (b >> bit & 1) * a;
  }
  return result & 0xFF;
}

/// Generator polynomial of [degree] without its leading coefficient.
List<int> generatorPolynomial(int degree) {
  final result = List.filled(degree, 0);
  result[degree - 1] = 1;
  var root = 1;
  for (var i = 0; i < degree; i++) {
    for (var j = 0; j < degree; j++) {
      result[j] = gfMultiply(result[j], root);
      if (j + 1 < degree) {
        result[j] ^= result[j + 1];
      }
    }
    root = gfMultiply(root, 2);
  }
  return result;
}

/// Error correction codewords of [data] for [generator].
List<int> remainder(List<int> data, List<int> generator) {
  final result = List.filled(generator.length, 0);
  for (final value in data) {
    final factor = value ^ result.first;
    for (var i = 0; i < result.length; i++) {
      final next = i + 1 < result.length ? result[i + 1] : 0;
      result[i] = next ^ gfMultiply(generator[i], factor);
    }
  }
  return result;
}
