import 'package:quail/src/api/quail_exception.dart';
import 'package:quail/src/core/core_buffer.dart';
import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/native/native_core.dart'
    if (dart.library.js_interop) 'package:quail/src/core/web/web_core.dart'
    as platform;

/// The C ABI major version these bindings were written against.
const int quailAbiMajor = 0;

/// The platform's core. On the web it throws a `StateError` until
/// `Quail.initialize` has loaded the module, and a
/// `CoreUnavailableException` when the module could not load.
CoreCalls get core => platform.platformCore();

/// Throws a [StateError] when the packed [version] has another ABI major
/// than these bindings.
void checkAbi(int version) {
  if (version >> 16 != quailAbiMajor) {
    throw StateError(
      'quail native library ABI ${version >> 16} does not match the Dart '
      'bindings ($quailAbiMajor).',
    );
  }
}

/// The core after checking that its ABI major matches these bindings.
CoreCalls checkedCore() {
  final calls = core;
  checkAbi(calls.abiVersion());
  return calls;
}

/// Throws a [QuailException] for [operation] when [status] is not 0.
void checkStatus(int status, String operation) {
  if (status != 0) {
    final calls = core;
    throw QuailException(
      operation,
      status,
      cString(calls, calls.statusMessage(status)),
    );
  }
}
