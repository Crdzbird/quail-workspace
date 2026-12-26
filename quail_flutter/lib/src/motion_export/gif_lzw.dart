import 'dart:typed_data';

/// [indices] (palette indexes below 256) compressed with GIF's variable
/// width LZW, minimum code size 8, packed least significant bit first and
/// split into sub-blocks of at most 255 bytes, ending with an empty one.
Uint8List gifLzw(Uint8List indices) {
  const clear = 256;
  const end = 257;
  final out = BytesBuilder();
  var bits = 0;
  var count = 0;
  final block = <int>[];
  void emit(int code, int size) {
    bits |= code << count;
    count += size;
    while (count >= 8) {
      block.add(bits & 0xFF);
      bits >>= 8;
      count -= 8;
      if (block.length == 255) {
        out
          ..addByte(255)
          ..add(block);
        block.clear();
      }
    }
  }

  var size = 9;
  var next = end + 1;
  var table = <int, int>{};
  emit(clear, size);
  var prefix = indices.isEmpty ? 0 : indices[0];
  for (var i = 1; i < indices.length; i++) {
    final k = indices[i];
    final key = prefix << 8 | k;
    final known = table[key];
    if (known != null) {
      prefix = known;
      continue;
    }
    emit(prefix, size);
    prefix = k;
    if (next == 4096) {
      emit(clear, size);
      next = end + 1;
      size = 9;
      table = <int, int>{};
      continue;
    }
    if (next >= 1 << size) {
      size++;
    }
    table[key] = next++;
  }
  emit(prefix, size);
  emit(end, size);
  if (count > 0) {
    block.add(bits & 0xFF);
  }
  if (block.isNotEmpty) {
    out
      ..addByte(block.length)
      ..add(block);
  }
  out.addByte(0);
  return out.toBytes();
}
