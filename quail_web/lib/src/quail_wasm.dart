import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:quail_web/src/js/module_loader.dart';
import 'package:quail_web/src/js/quail_module.dart';

/// The quail core running as WebAssembly in this page.
final class QuailWasm {
  new _(this._module);

  final QuailModule _module;

  /// Default URL of the loader script for a Flutter web app.
  static const String defaultScriptUrl =
      'assets/packages/quail_web/assets/quail.js';

  /// Loads the module from [scriptUrl]; [wasmUrl] overrides where the binary
  /// is fetched from (by default, next to the script).
  static Future<QuailWasm> load({
    String scriptUrl = defaultScriptUrl,
    String? wasmUrl,
  }) async => QuailWasm._(await loadQuailModule(scriptUrl, wasmUrl));

  /// The packed C ABI version.
  int get abiVersion => _module.qrAbiVersion();

  /// Whether the build contains the reader.
  bool get hasReader => _module.qrHasReader() == 1;

  /// M0 spike: decodes a gray8 image. Returns the status and text, if any.
  ({int status, String? text}) spikeDecodeGray8(
    Uint8List pixels,
    int width,
    int height,
  ) {
    const capacity = 4096;
    final input = _module.malloc(pixels.length);
    final text = _module.malloc(capacity);
    final length = _module.malloc(4);
    try {
      _module.heapU8.toDart.setAll(input, pixels);
      final status = _module.qrSpikeDecodeGray8(
        input,
        width,
        height,
        width,
        text,
        capacity,
        length,
      );
      if (status != 0) {
        return (status: status, text: null);
      }
      final size = _module.heap32.toDart[length >> 2];
      final bytes = _module.heapU8.toDart.sublist(text, text + size);
      return (status: status, text: utf8.decode(bytes));
    } finally {
      _module
        ..free(input)
        ..free(text)
        ..free(length);
    }
  }
}
