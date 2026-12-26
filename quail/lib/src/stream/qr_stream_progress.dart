import 'package:meta/meta.dart';

/// How far a data stream has come at the receiver (ADR 0076).
@immutable
final class QrStreamProgress {
  /// Creates a progress report.
  const factory({
    required int streamId,
    required int useful,
    required int blocks,
    required int frames,
    required int duplicates,
  }) = QrStreamProgress._;

  const new _({
    required this.streamId,
    required this.useful,
    required this.blocks,
    required this.frames,
    required this.duplicates,
  });

  /// The stream's id.
  final int streamId;

  /// Frames that added information so far; the file is solved when this
  /// reaches [blocks].
  final int useful;

  /// Blocks in the file.
  final int blocks;

  /// Distinct frames received.
  final int frames;

  /// Frames received again and ignored.
  final int duplicates;

  /// Share of the way to a solved file, 0 to 1.
  double get fraction => useful / blocks;

  /// Whether the file is solved.
  bool get done => useful == blocks;
}
