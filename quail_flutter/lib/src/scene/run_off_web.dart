/// Runs [work] inline: the web has no isolates (ADR 0023).
Future<T> runOff<T>(T Function() work) => Future(work);
