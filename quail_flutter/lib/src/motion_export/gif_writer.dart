import 'dart:typed_data';

import 'package:quail_flutter/src/motion_export/gif_lzw.dart';

void _u16(BytesBuilder b, int v) => b
  ..addByte(v & 0xFF)
  ..addByte(v >> 8);

/// A looping GIF89a of [indexed] frames, [width] by [height], with one
/// 256 colour [palette]; [delays] are in hundredths of a second.
Uint8List gifFile(
  int width,
  int height,
  Uint8List palette,
  List<Uint8List> indexed,
  List<int> delays,
) {
  final b = BytesBuilder()..add('GIF89a'.codeUnits);
  _u16(b, width);
  _u16(b, height);
  b
    ..add([0xF7, 0, 0])
    ..add(palette)
    ..add([0x21, 0xFF, 0x0B])
    ..add('NETSCAPE2.0'.codeUnits)
    ..add([3, 1, 0, 0, 0]);
  for (var i = 0; i < indexed.length; i++) {
    b.add([0x21, 0xF9, 4, 0x04]);
    _u16(b, delays[i]);
    b.add([0, 0, 0x2C]);
    _u16(b, 0);
    _u16(b, 0);
    _u16(b, width);
    _u16(b, height);
    b
      ..add([0, 8])
      ..add(gifLzw(indexed[i]));
  }
  b.addByte(0x3B);
  return b.toBytes();
}
