import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/flutter_image_decoder.dart';
import 'package:quail_flutter/src/scanner/reader_slot.dart';
import 'package:quail_flutter/src/scanner/scanner_failure.dart';
import 'package:quail_flutter/src/scanner/scanner_session.dart';
import 'package:quail_flutter/src/scanner/scanner_state.dart';

/// The steps behind `ScannerController`, run one at a time.
final class ScannerCommands {
  /// Creates the steps for a frame source.
  factory(FrameSource source, ReaderSlot reader) = ScannerCommands._;

  new _(this._source, this.reader);

  final FrameSource _source;

  /// What the scanner is doing.
  final ValueNotifier<ScannerState> state = ValueNotifier(const ScannerIdle());

  /// Where events go.
  final StreamController<ScanEvent> events = StreamController.broadcast();

  /// The run's outputs and settings.
  late final session = ScannerSession(events);

  /// The reader.
  final ReaderSlot reader;

  Future<void> _chain = Future.value();

  /// Runs [step] after every step before it.
  Future<void> serial(Future<void> Function() step) {
    final next = _chain.then((_) => step());
    _chain = next.then((_) {}, onError: (Object _) {});
    return next;
  }

  /// Starts reading unless already running.
  Future<void> start() async {
    if (state.value is ScannerRunning) return;
    state.value = const ScannerStarting();
    try {
      final ready = await reader.ready;
      await _source.start();
      session.run(ready, _source, _fail);
      state.value = const ScannerRunning();
    } on Object catch (error) {
      _fail(error);
    }
  }

  /// Stops reading and the source, then shows [next].
  Future<void> halt(ScannerState next) async {
    await session.halt();
    await _source.stop();
    state.value = next;
  }

  /// Stops and shows [ScannerIdle].
  Future<void> stop() => halt(const ScannerIdle());

  /// Pauses when running.
  Future<void> pause() async =>
      state.value is ScannerRunning ? await halt(const ScannerPaused()) : null;

  /// Resumes when paused.
  Future<void> resume() async =>
      state.value is ScannerPaused ? await start() : null;

  /// Reads encoded image [bytes] as one frame and reports it.
  Future<QrScanFrame> readImage(Uint8List bytes) async {
    final scan = await (await reader.ready).decodeImage(
      bytes,
      decodeImageBytes,
    );
    session.add(scan);
    return scan;
  }

  /// Pauses in the background and resumes in the foreground.
  void lifecycle(AppLifecycleState app) => _chain = _chain
      .then((_) => app == AppLifecycleState.resumed ? resume() : pause())
      .then((_) {}, onError: _fail);

  void _fail(Object error) => state.value = ScannerFailed(
    error is ScannerFailure ? error : SourceFailed(error),
  );

  /// Stops and releases everything.
  Future<void> dispose() async {
    await halt(const ScannerIdle());
    await reader.close();
    await _source.dispose();
    await events.close();
  }
}
