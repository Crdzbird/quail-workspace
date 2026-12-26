import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';

int _paeth(int a, int b, int c) {
  final p = a + b - c;
  final (pa, pb, pc) = ((p - a).abs(), (p - b).abs(), (p - c).abs());
  return pa <= pb && pa <= pc ? a : (pb <= pc ? b : c);
}

Uint8List _unfilter(Uint8List raw, int width, int height, int bpp) {
  final stride = width * bpp;
  final out = Uint8List(stride * height);
  for (var y = 0; y < height; y++) {
    final type = raw[y * (stride + 1)];
    final src = y * (stride + 1) + 1;
    for (var i = 0; i < stride; i++) {
      final o = y * stride + i;
      final a = i >= bpp ? out[o - bpp] : 0;
      final b = y > 0 ? out[o - stride] : 0;
      final c = i >= bpp && y > 0 ? out[o - stride - bpp] : 0;
      final add = switch (type) {
        1 => a,
        2 => b,
        3 => (a + b) >> 1,
        4 => _paeth(a, b, c),
        _ => 0,
      };
      out[o] = (raw[src + i] + add) & 255;
    }
  }
  return out;
}

/// The 8-bit, non-interlaced PNG in [bytes] (gray or RGB, with or
/// without alpha, as scanners and `pdftoppm` write them) as a gray frame
/// for the reader, transparent pixels over white (ADR 0082).
FrameView pngFrame(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  final idat = BytesBuilder(copy: false);
  var (width, height, depth, color, interlace) = (0, 0, 0, 0, 0);
  for (var at = 8; at + 8 <= bytes.length;) {
    final length = d.getUint32(at);
    final type = String.fromCharCodes(bytes, at + 4, at + 8);
    final body = Uint8List.sublistView(bytes, at + 8, at + 8 + length);
    if (type == 'IHDR') {
      (width, height) = (d.getUint32(at + 8), d.getUint32(at + 12));
      (depth, color, interlace) = (body[8], body[9], body[12]);
    }
    if (type == 'IDAT') {
      idat.add(body);
    }
    at += 12 + length;
  }
  final channels = switch (color) {
    0 => 1,
    2 => 3,
    4 => 2,
    6 => 4,
    _ => 0,
  };
  if (depth != 8 || channels == 0 || interlace != 0) {
    throw const FormatException('Only 8-bit, non-interlaced gray or RGB.');
  }
  final raw = Uint8List.fromList(zlib.decode(idat.takeBytes()));
  final px = _unfilter(raw, width, height, channels);
  final gray = Uint8List(width * height);
  for (var i = 0; i < gray.length; i++) {
    final p = i * channels;
    final rgb = channels < 3
        ? px[p]
        : (px[p] * 299 + px[p + 1] * 587 + px[p + 2] * 114) ~/ 1000;
    final alpha = channels.isEven ? px[p + channels - 1] : 255;
    gray[i] = (rgb * alpha + 255 * (255 - alpha)) ~/ 255;
  }
  return FrameView(pixels: gray, width: width, height: height);
}
