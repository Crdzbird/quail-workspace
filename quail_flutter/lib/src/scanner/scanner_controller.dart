import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/reader_slot.dart';
import 'package:quail_flutter/src/scanner/scanner_commands.dart';
import 'package:quail_flutter/src/scanner/scanner_state.dart';

/// A scanner without any widget (R21, ADR 0020): [source], a reader
/// isolate, tracking and hints; commands run one at a time in call order.
final class ScannerController with WidgetsBindingObserver {
  /// Creates a controller over [source].
  factory({
    required FrameSource source,
    QrReadPipeline pipeline,
    bool charsetFallback,
  }) = ScannerController._;

  new _({
    required this.source,
    QrReadPipeline pipeline = QrReadPipeline.balanced,
    bool charsetFallback = false,
  }) : _commands = ScannerCommands(
         source,
         ReaderSlot(pipeline, charsetFallback: charsetFallback),
       );

  /// Where frames come from.
  final FrameSource source;

  final ScannerCommands _commands;

  /// What the scanner is doing.
  ValueListenable<ScannerState> get state => _commands.state;

  /// The latest frame read, with its results.
  ValueListenable<QrScanFrame?> get frame => _commands.session.frame;

  /// The scan hints in force (R18).
  ValueListenable<Set<ScanHint>> get hints => _commands.session.hints;

  /// Codes appearing, moving and getting lost, and every frame (R16).
  Stream<ScanEvent> get events => _commands.events.stream;

  /// Starts the source and the reader; failures become [ScannerFailed].
  Future<void> start() => _commands.serial(_commands.start);

  /// Stops reading; [start] may follow.
  Future<void> stop() => _commands.serial(_commands.stop);

  /// Pauses a running scanner.
  Future<void> pause() => _commands.serial(_commands.pause);

  /// Resumes a paused scanner.
  Future<void> resume() => _commands.serial(_commands.resume);

  /// Holds the preview and stops reporting frames.
  Future<void> freeze() =>
      _commands.serial(() => _commands.session.freeze(source, on: true));

  /// Undoes [freeze] and forgets tracked codes.
  Future<void> unfreeze() =>
      _commands.serial(() => _commands.session.freeze(source, on: false));

  /// Reads with [pipeline] from the next frame on.
  void setPipeline(QrReadPipeline pipeline) =>
      _commands.reader.configure(pipeline);

  /// Tracks codes under [policy] from now on.
  void setPolicy(QrScanPolicy policy) =>
      _commands.session.tracker = ScanTracker(policy: policy);

  /// Debounces hints under [policy] from now on.
  void setHintPolicy(QrHintPolicy policy) =>
      _commands.session.advisor = ScanHintAdvisor(policy: policy);

  /// Reads only inside [crop] (frame pixels) and keeps what [keep] accepts.
  /// `QuailScanner` sets this from its window on every build.
  void setWindow(QrRect? crop, {bool Function(QrReadResult result)? keep}) =>
      _commands.session
        ..crop = crop
        ..keep = keep;

  /// Reads encoded image [bytes] (a gallery pick) and reports its codes.
  Future<QrScanFrame> readImage(Uint8List bytes) => _commands.readImage(bytes);

  /// Pauses in the background and resumes after; calling it twice is safe.
  void bindLifecycle() => WidgetsBinding.instance
    ..removeObserver(this)
    ..addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _commands.lifecycle(state);

  /// Stops everything and releases the reader and the source.
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _commands.serial(_commands.dispose);
  }
}
