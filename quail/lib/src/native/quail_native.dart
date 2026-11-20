@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

/// M0 spike: decodes the first QR code in a gray8 image. Native only; the
/// rest of the core is bound in `lib/src/core/native/`.
@Native<
  Int32 Function(
    Pointer<Uint8>,
    Int32,
    Int32,
    Int32,
    Pointer<Uint8>,
    Int32,
    Pointer<Int32>,
  )
>(symbol: 'qr_spike_decode_gray8')
external int qrSpikeDecodeGray8(
  Pointer<Uint8> pixels,
  int width,
  int height,
  int rowStride,
  Pointer<Uint8> text,
  int textCapacity,
  Pointer<Int32> textLength,
);
