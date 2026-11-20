import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:quail/src/core/web/web_core.dart';
import 'package:quail/src/core/web/worker_transport.dart';
import 'package:quail/src/reader/inline_transport.dart';
import 'package:quail/src/reader/reader_transport.dart';

/// A Web Worker running its own core, or the main thread when no Worker
/// can start (ADR 0023). Needs `Quail.initialize` first.
Future<ReaderTransport> spawnTransport() async {
  final urls =
      platformUrls() ??
      (throw StateError('Call Quail.initialize() before QuailReader.spawn.'));
  platformCore();
  if (!globalContext.has('Worker')) {
    return InlineTransport();
  }
  try {
    return await WorkerTransport.start(urls);
  } on Object {
    return InlineTransport();
  }
}
