import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/native/quail_native.dart';

/// M0 spike result: the native status code and the decoded text, if any.
typedef SpikeDecodeResult = ({int status, String? text});

/// Decodes the first QR code in a gray8 image through the native reader.
///
/// Copies [pixels] once into native memory. Spike only; replaced in M6.
SpikeDecodeResult spikeDecodeGray8(Uint8List pixels, int width, int height) {
  return using((arena) {
    final native = arena<Uint8>(pixels.length);
    native.asTypedList(pixels.length).setAll(0, pixels);
    const capacity = 4096;
    final text = arena<Uint8>(capacity);
    final length = arena<Int32>();
    final status = qrSpikeDecodeGray8(
      native,
      width,
      height,
      width,
      text,
      capacity,
      length,
    );
    if (status != 0) {
      return (status: status, text: null);
    }
    final bytes = text.asTypedList(length.value);
    return (status: status, text: utf8.decode(bytes));
  });
}
