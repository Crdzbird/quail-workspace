import 'package:quail/quail.dart';
import 'package:quail_flutter/src/motion_export/gif_palette.dart';
import 'package:quail_flutter/src/motion_export/gif_writer.dart';
import 'package:quail_flutter/src/motion_export/motion_frames.dart';
import 'package:quail_flutter/src/motion_export/qr_motion_gif.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// [code]'s reveal, or its morph from [from], as a looping GIF of [frames]
/// frames [size] pixels square at [fps], holding the settled code for
/// [hold]; every frame is read back to report where it scans (ADR 0059).
Future<QrMotionGif> codeGif(
  QuailCode code, {
  QuailCode? from,
  int frames = 24,
  int size = 256,
  int fps = 20,
  Duration hold = const Duration(seconds: 1),
}) async {
  final rgba = await motionFrames(code, from: from, frames: frames, size: size);
  final reads = [
    for (final f in rgba)
      decodeFrame(
            FrameView(
              pixels: f,
              width: size,
              height: size,
              format: QrPixelFormat.rgba8888,
            ),
          ).results.firstOrNull?.text ==
          code.data,
  ];
  final (palette, indexed) = gifPalette(rgba);
  final step = (100 / fps).round();
  final delays = List.filled(frames, step)
    ..[frames - 1] = step + hold.inMilliseconds ~/ 10;
  return QrMotionGif(gifFile(size, size, palette, indexed, delays), reads);
}
