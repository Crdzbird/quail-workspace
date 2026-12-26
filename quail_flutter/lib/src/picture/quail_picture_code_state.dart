import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/display/resolve_image.dart';
import 'package:quail_flutter/src/picture/picture_painter.dart';
import 'package:quail_flutter/src/picture/quail_picture_code.dart';

/// State of [QuailPictureCode]: builds the picture once per input.
final class QuailPictureCodeState extends State<QuailPictureCode> {
  late Future<QrPicture> _picture = _build();

  Future<QrPicture> _build() async {
    final image = (await resolveImage(widget.image))!;
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final frame = FrameView(
      pixels: data!.buffer.asUint8List(),
      width: image.width,
      height: image.height,
      format: QrPixelFormat.rgba8888,
    );
    final code = const QrEncoder(options: EncodeOptions(ecc: EccLevel.high))
        .encode(widget.data);
    return pictureCode(code, widget.data, frame, cameraBlur: widget.cameraBlur);
  }

  @override
  void didUpdateWidget(QuailPictureCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data ||
        oldWidget.image != widget.image ||
        oldWidget.cameraBlur != widget.cameraBlur) {
      _picture = _build();
    }
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: FutureBuilder<QrPicture>(
      future: _picture,
      builder: (_, s) => switch (s.data) {
        final p? => CustomPaint(
          painter: PicturePainter(p, 4, widget.foreground, widget.background),
        ),
        null => const SizedBox.expand(),
      },
    ),
  );
}
