/// Thrown on the web when the core's WASM module could not load (for
/// example under a Content Security Policy without `'wasm-unsafe-eval'`).
/// Encoding still works with the pure-Dart encoder; shapes, exports, the
/// analyzer and the reader need the core (ADR 0023).
final class CoreUnavailableException implements Exception {
  /// Creates the exception with the loading failure's [reason].
  const factory(String reason) = CoreUnavailableException._;

  const new _(this.reason);

  /// Why the module could not load.
  final String reason;

  @override
  String toString() => 'CoreUnavailableException: $reason';
}
