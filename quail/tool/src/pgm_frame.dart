import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';

/// Reads a binary 8-bit PGM (P5) file as a gray frame.
FrameView readPgm(String path) {
  final bytes = File(path).readAsBytesSync();
  final header = String.fromCharCodes(bytes.sublist(0, 32))
      .split(RegExp(r'\s+'));
  final width = int.parse(header[1]);
  final height = int.parse(header[2]);
  return FrameView(
    pixels: Uint8List.sublistView(bytes, bytes.length - width * height),
    width: width,
    height: height,
  );
}
