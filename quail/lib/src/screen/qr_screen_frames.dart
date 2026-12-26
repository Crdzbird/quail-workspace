import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/screen/screen_light.dart';

/// The two frames of an invisible screen code (ADR 0086), grey pixels
/// row by row: shown in turn quickly, people see their average, the
/// [background], while a camera with a short exposure sees the code.
/// Make them with `screenFrames`.
@immutable
final class QrScreenFrames {
  /// Creates the frames.
  const factory({
    required Uint8List first,
    required Uint8List second,
    required Uint8List background,
    required int width,
  }) = QrScreenFrames._;

  const new _({
    required this.first,
    required this.second,
    required this.background,
    required this.width,
  });

  /// The first frame.
  final Uint8List first;

  /// The second frame.
  final Uint8List second;

  /// The picture people should see.
  final Uint8List background;

  /// Pixels across; the frames are square.
  final int width;

  /// The largest change in relative luminance between the frames.
  double get swing {
    var most = 0.0;
    for (var i = 0; i < first.length; i++) {
      final d = (linearOf(first[i]) - linearOf(second[i])).abs();
      most = d > most ? d : most;
    }
    return most;
  }

  /// What the eye sees when the frames alternate fast enough: each
  /// pixel's mean linear light, as an sRGB level.
  Uint8List perceived() => Uint8List.fromList([
    for (var i = 0; i < first.length; i++)
      levelOf((linearOf(first[i]) + linearOf(second[i])) / 2).round(),
  ]);

  /// The largest difference, in grey levels, between [perceived] and the
  /// [background]: what stays visible of the code.
  int get residue {
    final seen = perceived();
    var most = 0;
    for (var i = 0; i < seen.length; i++) {
      final d = (seen[i] - background[i]).abs();
      most = d > most ? d : most;
    }
    return most;
  }
}
