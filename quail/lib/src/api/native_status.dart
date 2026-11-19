import 'package:ffi/ffi.dart';
import 'package:quail/src/api/quail_exception.dart';
import 'package:quail/src/native/abi.dart';
import 'package:quail/src/native/quail_native.dart';

final int _loadedAbi = quailAbiVersion();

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

/// Throws a [StateError] when the loaded library has another ABI major.
void ensureAbi() => checkAbi(_loadedAbi);

/// Throws a [QuailException] for [operation] when [status] is not 0.
void checkStatus(int status, String operation) {
  if (status != 0) {
    throw QuailException(
      operation,
      status,
      qrStatusMessage(status).toDartString(),
    );
  }
}
