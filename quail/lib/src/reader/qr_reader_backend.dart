/// Where a `QuailReader` decodes (ADR 0008, ADR 0023).
enum QrReaderBackend {
  /// A worker isolate on native targets.
  isolate,

  /// A Web Worker with its own WASM module.
  worker,

  /// The page's main thread, throttled, when no Worker can start.
  mainThread,
}
