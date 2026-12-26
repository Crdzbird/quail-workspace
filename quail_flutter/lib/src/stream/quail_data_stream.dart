import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/stream/quail_data_stream_state.dart';

/// Shows the frames of a [stream] in a loop, [framesPerSecond] of them
/// each second (ADR 0076), for a camera running `QrStreamReceiver` to
/// collect. Frames never repeat until 2^32 - 1, so every frame a camera
/// catches can add information.
final class QuailDataStream extends StatefulWidget {
  /// Shows [stream].
  const factory({
    required QrDataStream stream,
    double framesPerSecond,
    EccLevel ecc,
    QrBrush foreground,
    QrBrush background,
    void Function(int frame)? onFrame,
    Key? key,
  }) = QuailDataStream._;

  const new _({
    required this.stream,
    this.framesPerSecond = 8,
    this.ecc = EccLevel.low,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    this.onFrame,
    super.key,
  });

  /// The file to send.
  final QrDataStream stream;

  /// Frames shown per second.
  final double framesPerSecond;

  /// Error correction of each frame's code.
  final EccLevel ecc;

  /// Brush of the dark modules.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  /// Called with the number of each frame shown.
  final void Function(int frame)? onFrame;

  @override
  State<QuailDataStream> createState() => QuailDataStreamState();
}
