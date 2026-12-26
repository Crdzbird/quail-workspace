import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';

/// Batch scanning (ADR 0044): collects every code a controller confirms
/// into [batch], once per code, and notifies listeners when it changes.
/// `onNew` runs for each code not seen before, for a sound or a tick.
final class ScanBatch extends ChangeNotifier {
  /// Starts collecting from [controller].
  factory(
    ScannerController controller, {
    QrBatch? batch,
    ValueChanged<QrBatchEntry>? onNew,
  }) = ScanBatch._;

  new _(ScannerController controller, {QrBatch? batch, this.onNew})
    : batch = batch ?? QrBatch() {
    _events = controller.events.listen(_onEvent);
  }

  /// The codes so far.
  final QrBatch batch;

  /// Runs for each new code.
  final ValueChanged<QrBatchEntry>? onNew;

  late final StreamSubscription<ScanEvent> _events;

  void _onEvent(ScanEvent event) {
    if (event is! CodeAppeared) {
      return;
    }
    final fresh = batch.add(event.code.result);
    notifyListeners();
    if (fresh) {
      onNew?.call(batch.entries.last);
    }
  }

  /// Removes the code with [key].
  void remove(String key) {
    batch.remove(key);
    notifyListeners();
  }

  /// Empties the batch.
  void clear() {
    batch.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_events.cancel());
    super.dispose();
  }
}
