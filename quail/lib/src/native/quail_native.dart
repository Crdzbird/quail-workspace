@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// Returns the packed C ABI version of the loaded library.
@Native<Uint32 Function()>(symbol: 'qr_abi_version', isLeaf: true)
external int qrAbiVersion();

/// Returns 1 when the library was built with the reader.
@Native<Int32 Function()>(symbol: 'qr_has_reader', isLeaf: true)
external int qrHasReader();

/// Returns a static description of a status code.
@Native<Pointer<Utf8> Function(Int32)>(
  symbol: 'qr_status_message',
  isLeaf: true,
)
external Pointer<Utf8> qrStatusMessage(int status);

/// Start of a library-owned buffer.
@Native<Pointer<Uint8> Function(Pointer<Void>)>(
  symbol: 'qr_buffer_data',
  isLeaf: true,
)
external Pointer<Uint8> qrBufferData(Pointer<Void> buffer);

/// Size of a library-owned buffer in bytes.
@Native<Int64 Function(Pointer<Void>)>(symbol: 'qr_buffer_size', isLeaf: true)
external int qrBufferSize(Pointer<Void> buffer);

/// Frees a library-owned buffer; used as a native finalizer.
@Native<Void Function(Pointer<Void>)>(symbol: 'qr_buffer_free', isLeaf: true)
external void qrBufferFree(Pointer<Void> buffer);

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
