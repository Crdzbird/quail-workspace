import 'dart:ffi';

/// Returns the packed C ABI version of the loaded library.
@Native<Uint32 Function()>(symbol: 'qr_abi_version', isLeaf: true)
external int qrAbiVersion();

/// Returns 1 when the library was built with the reader.
@Native<Int32 Function()>(symbol: 'qr_has_reader', isLeaf: true)
external int qrHasReader();

/// M0 spike: decodes the first QR code in a gray8 image.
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
