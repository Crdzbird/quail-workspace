import 'dart:async';
import 'dart:isolate';

import 'package:quail/src/reader/qr_scan_frame.dart';

/// Handles messages from the reader's worker: its send port first, then
/// `(id, result or error)` pairs that complete [pending] requests.
void Function(Object? message) replyHandler(
  Map<int, Completer<QrScanFrame>> pending,
  Completer<SendPort> worker,
) => (message) {
  if (message is SendPort) {
    worker.complete(message);
    return;
  }
  final (id, result) = message! as (int, Object);
  final done = pending.remove(id);
  if (result is QrScanFrame) {
    done?.complete(result);
    return;
  }
  done?.completeError(result);
};
