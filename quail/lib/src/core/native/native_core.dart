import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/native/ffi_calls.dart';
import 'package:quail/src/core/quail_backend.dart';

/// The native core through `dart:ffi`.
CoreCalls platformCore() => const FfiCalls();

/// Nothing to load on native targets.
Future<QuailBackend> initializePlatform({
  Uri? scriptUrl,
  Uri? wasmUrl,
  Uri? workerUrl,
}) => Future.syncValue(QuailBackend.native);

/// Always [QuailBackend.native].
QuailBackend? platformBackend() => QuailBackend.native;
