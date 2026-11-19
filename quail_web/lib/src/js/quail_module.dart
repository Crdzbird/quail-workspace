import 'dart:js_interop';

/// The Emscripten module instance of the quail WASM build.
extension type QuailModule._(JSObject _) implements JSObject {
  /// The WASM heap as bytes. Re-read after every allocation.
  @JS('HEAPU8')
  external JSUint8Array get heapU8;

  /// The WASM heap as 32-bit integers. Re-read after every allocation.
  @JS('HEAP32')
  external JSInt32Array get heap32;

  /// Allocates [size] bytes on the WASM heap.
  @JS('_malloc')
  external int malloc(int size);

  /// Frees a pointer returned by [malloc].
  @JS('_free')
  external void free(int pointer);

  /// Returns the packed C ABI version.
  @JS('_qr_abi_version')
  external int qrAbiVersion();

  /// Returns 1 when the build contains the reader.
  @JS('_qr_has_reader')
  external int qrHasReader();

  /// M0 spike: decodes the first QR code in a gray8 image.
  @JS('_qr_spike_decode_gray8')
  external int qrSpikeDecodeGray8(
    int pixels,
    int width,
    int height,
    int rowStride,
    int text,
    int textCapacity,
    int textLength,
  );
}
