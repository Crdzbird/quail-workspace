import 'dart:isolate';

/// Runs [work] on a short-lived isolate.
Future<T> runOff<T>(T Function() work) => Isolate.run(work);
