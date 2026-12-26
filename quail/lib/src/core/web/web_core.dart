import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/core_unavailable.dart';
import 'package:quail/src/core/quail_backend.dart';
import 'package:quail/src/core/web/module_loader.dart';
import 'package:quail/src/core/web/wasm_calls.dart';

CoreCalls? _calls;
String? _failure;
Future<QuailBackend>? _loading;
({Uri script, Uri wasm, Uri worker})? _urls;

/// Absolute URLs of the loader, the binary and the reader worker script,
/// once [initializePlatform] was called.
({Uri script, Uri wasm, Uri worker})? platformUrls() => _urls;

/// The WASM core once loaded.
CoreCalls platformCore() {
  final calls = _calls;
  if (calls != null) {
    return calls;
  }
  final failure = _failure;
  if (failure != null) {
    throw CoreUnavailableException(failure);
  }
  throw StateError('Call Quail.initialize() before using quail on the web.');
}

Future<QuailBackend> _load(Uri scriptUrl, Uri? wasmUrl) async {
  try {
    _calls = WasmCalls(await loadQuailModule(scriptUrl, wasmUrl));
    return QuailBackend.wasm;
  } on Object catch (error) {
    _failure = '$error';
    return QuailBackend.dartFallback;
  }
}

/// Loads the module once; later calls with the same URLs return the first
/// result, and calls with other URLs throw a [StateError].
Future<QuailBackend> initializePlatform({
  Uri? scriptUrl,
  Uri? wasmUrl,
  Uri? workerUrl,
}) {
  final script = Uri.base.resolveUri(scriptUrl ?? Uri.parse('quail.js'));
  final urls = (
    script: script,
    wasm: Uri.base.resolveUri(wasmUrl ?? script.resolve('quail.wasm')),
    worker: Uri.base.resolveUri(
      workerUrl ?? script.resolve('quail_reader_worker.js'),
    ),
  );
  if (_urls != null && _urls != urls) {
    throw StateError('quail is already initialized with other URLs: $_urls');
  }
  _urls = urls;
  return _loading ??= _load(script, wasmUrl);
}

/// The backend, or null before [initializePlatform] completes.
QuailBackend? platformBackend() => _calls != null
    ? QuailBackend.wasm
    : _failure != null
    ? QuailBackend.dartFallback
    : null;
