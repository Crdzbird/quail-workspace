import 'dart:js_interop';

/// The Emscripten module of the quail core (ADR 0023). Every `qr_*`
/// function of `quail.h` is exported with a leading underscore; 64-bit
/// integers cross as `BigInt`.
extension type QuailModule._(JSObject _) implements JSObject {
  /// The heap as bytes; re-read after every allocation, as growth replaces it.
  @JS('HEAPU8')
  external JSUint8Array get heapU8;

  /// The heap as `int32_t`.
  @JS('HEAP32')
  external JSInt32Array get heap32;

  /// The heap as `uint32_t`.
  @JS('HEAPU32')
  external JSUint32Array get heapU32;

  /// The heap as `double`.
  @JS('HEAPF64')
  external JSFloat64Array get heapF64;

  /// `malloc`.
  @JS('_malloc')
  external int malloc(int size);

  /// `free`.
  @JS('_free')
  external void free(int pointer);

  /// `qr_abi_version`.
  @JS('_qr_abi_version')
  external int qrAbiVersion();

  /// `qr_has_reader`.
  @JS('_qr_has_reader')
  external int qrHasReader();

  /// `qr_status_message`.
  @JS('_qr_status_message')
  external int qrStatusMessage(int status);

  /// `qr_buffer_data`.
  @JS('_qr_buffer_data')
  external int qrBufferData(int buffer);

  /// `qr_buffer_size`.
  @JS('_qr_buffer_size')
  external JSBigInt qrBufferSize(int buffer);

  /// `qr_buffer_free`.
  @JS('_qr_buffer_free')
  external void qrBufferFree(int buffer);
}
