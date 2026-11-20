import 'package:quail/quail.dart';

const bool _web = bool.fromEnvironment('dart.library.js_interop');

Uri _assets() {
  final path = Uri.base.path;
  final root = path.substring(0, path.lastIndexOf('/test/'));
  return Uri.base.replace(path: '$root/test/web_assets/quail.js');
}

/// Loads the core before a suite declares its tests: the WASM module built
/// into `test/web_assets` in a browser
/// (`tool/build_wasm.sh quail/test/web_assets`), nothing on the VM.
Future<void> useCore() async {
  final backend = await Quail.initialize(scriptUrl: _web ? _assets() : null);
  if (backend == QuailBackend.dartFallback) {
    throw StateError('The quail WASM module did not load.');
  }
}
