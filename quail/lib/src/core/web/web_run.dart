/// Runs [work] inline, as the web has no isolates.
Future<T> runOff<T>(T Function() work) => Future(work);
