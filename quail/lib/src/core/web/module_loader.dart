import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:quail/src/core/web/quail_module.dart';
import 'package:web/web.dart' as web;

@JS('createQuailModule')
external JSPromise<QuailModule> _createQuailModule(JSObject options);

/// Loads the Emscripten loader script at [scriptUrl] once, then instantiates
/// the module, fetching the WASM binary from [wasmUrl] when given (by
/// default next to the script). No inline script and no `eval`.
Future<QuailModule> loadQuailModule(Uri scriptUrl, Uri? wasmUrl) async {
  final script = web.HTMLScriptElement()..src = scriptUrl.toString();
  final loaded = script.onLoad.first;
  final failed = script.onError.first.then<void>(
    (_) => throw StateError('Could not load the quail script $scriptUrl.'),
  );
  web.document.head!.append(script);
  await Future.any([loaded, failed]);
  final options = JSObject();
  if (wasmUrl != null) {
    options['locateFile'] = ((
      JSString path,
      JSString prefix,
    ) => wasmUrl.toString().toJS).toJS;
  }
  return await _createQuailModule(options).toDart;
}
