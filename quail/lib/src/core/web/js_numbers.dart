import 'dart:js_interop';

@JS('BigInt')
external JSBigInt _bigInt(JSNumber value);

@JS('Number')
external JSNumber _number(JSBigInt value);

/// [value] as a JS `BigInt`, for `int64_t` parameters.
JSBigInt toBigInt(int value) => _bigInt(value.toJS);

/// A JS `BigInt` returned for an `int64_t` as a Dart [int].
int fromBigInt(JSBigInt value) => _number(value).toDartInt;

/// Bulk operations on the heap.
extension HeapBytes on JSUint8Array {
  /// Copies [source] to [offset].
  external void set(JSUint8Array source, int offset);

  /// Fills `[start, end)` with [value].
  external JSUint8Array fill(int value, int start, int end);

  /// A copy of `[start, end)`.
  external JSUint8Array slice(int start, int end);
}
