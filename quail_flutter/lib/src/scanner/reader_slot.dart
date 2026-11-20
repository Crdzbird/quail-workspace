import 'package:quail/quail.dart';

/// The scanner's reader, spawned on first use and reconfigured in place.
final class ReaderSlot {
  /// Creates an empty slot.
  factory(QrReadPipeline pipeline, {required bool charsetFallback}) =
      ReaderSlot._;

  new _(this._pipeline, {required this.charsetFallback});

  QrReadPipeline _pipeline;

  /// Whether text that is not UTF-8 may be guessed (ADR 0012).
  final bool charsetFallback;

  QuailReader? _reader;

  /// The reader, spawned if needed.
  Future<QuailReader> get ready async => _reader ??= await QuailReader.spawn(
    pipeline: _pipeline,
    charsetFallback: charsetFallback,
  );

  /// Uses [pipeline] from the next frame on.
  void configure(QrReadPipeline pipeline) {
    _pipeline = pipeline;
    _reader?.configure(pipeline, charsetFallback: charsetFallback);
  }

  /// Closes the reader, if one was spawned.
  Future<void> close() async {
    await _reader?.close();
  }
}
