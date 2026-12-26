import 'package:quail/src/analyzer/envelope_warning.dart';
import 'package:quail/src/core/native/native_core.dart'
    if (dart.library.js_interop) 'package:quail/src/core/web/web_core.dart'
    as platform;
import 'package:quail/src/core/quail_backend.dart';
import 'package:quail/src/native/abi.dart';

/// Loading the core (ADR 0023).
abstract final class Quail {
  /// Loads the core's WASM module on the web; completes at once on native
  /// targets. Every other call into quail on the web must wait for it.
  ///
  /// [scriptUrl] is the Emscripten loader (`quail.js`, by default next to
  /// the page), [wasmUrl] the binary and [workerUrl] the reader's worker
  /// script (`quail_reader_worker.js`), both by default next to the script.
  /// Flutter apps call `QuailWeb.ensureInitialized` from `quail_web`
  /// instead, which passes the package's asset URLs. Completes with
  /// [QuailBackend.dartFallback] when the module cannot load; later calls
  /// with the same URLs return the first result, and a call with other URLs
  /// throws a [StateError].
  static Future<QuailBackend> initialize({
    Uri? scriptUrl,
    Uri? wasmUrl,
    Uri? workerUrl,
  }) => platform.initializePlatform(
    scriptUrl: scriptUrl,
    wasmUrl: wasmUrl,
    workerUrl: workerUrl,
  );

  /// The backend in use, or null on the web before [initialize] completes.
  static QuailBackend? get backend => platform.platformBackend();

  /// The packed `(major << 16) | minor` C ABI version of the loaded core.
  static int get abiVersion => quailAbiVersion();

  /// Whether the loaded core contains the reader; false in apps built with
  /// the `reader: false` hook option.
  static bool get hasReader => quailHasReader();

  /// Called in debug builds for each distinct style outside the safe
  /// envelope (ADR 0022). Replace it to route the warnings elsewhere or to
  /// silence them; release builds never call it.
  static QrEnvelopeWarning get onEnvelopeWarning => envelopeWarning;

  static set onEnvelopeWarning(QrEnvelopeWarning to) => envelopeWarning = to;
}
