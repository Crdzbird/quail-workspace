import 'package:quail/src/core/native/native_run.dart'
    if (dart.library.js_interop) 'package:quail/src/core/web/web_run.dart'
    as platform;

/// Runs [work] off the calling isolate where the platform has isolates (a
/// short-lived one through `Isolate.run`), and inline on the web, which has
/// none (ADR 0023).
Future<T> runOff<T>(T Function() work) => platform.runOff(work);
