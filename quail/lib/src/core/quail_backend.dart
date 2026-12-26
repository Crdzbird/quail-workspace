/// Which implementation runs the core (ADR 0023).
enum QuailBackend {
  /// The native library through `dart:ffi`.
  native,

  /// The WebAssembly module in the page.
  wasm,

  /// The module could not load: the encoder runs the pure-Dart reference
  /// encoder and everything else reports `CoreUnavailableException`.
  dartFallback,
}
