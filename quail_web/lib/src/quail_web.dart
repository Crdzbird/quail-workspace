import 'package:quail/quail.dart';
import 'package:quail_web/src/asset_url_native.dart'
    if (dart.library.js_interop) 'package:quail_web/src/asset_url_web.dart'
    as urls;

/// Loads quail's core in a Flutter app (ADR 0023).
abstract final class QuailWeb {
  /// Asset key of the Emscripten loader script.
  static const String scriptAsset = 'packages/quail_web/assets/quail.js';

  /// Asset key of the WASM binary.
  static const String wasmAsset = 'packages/quail_web/assets/quail.wasm';

  /// Asset key of the reader's Web Worker script.
  static const String workerAsset =
      'packages/quail_web/assets/quail_reader_worker.js';

  /// Calls `Quail.initialize` with this package's asset URLs on the web, and
  /// completes at once on other platforms. Call it in `main` before
  /// `runApp`; later calls return the first result.
  static Future<QuailBackend> ensureInitialized() => Quail.initialize(
    scriptUrl: urls.assetUrl(scriptAsset),
    wasmUrl: urls.assetUrl(wasmAsset),
    workerUrl: urls.assetUrl(workerAsset),
  );
}
