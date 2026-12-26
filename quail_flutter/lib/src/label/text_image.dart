import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// [text] drawn in [style] as an image, [pixelRatio] pixels per logical
/// pixel, transparent around the glyphs (ADR 0034).
@immutable
final class TextImage extends ImageProvider<TextImage> {
  /// Creates the image of [text].
  const factory(String text, {required TextStyle style, double pixelRatio}) =
      TextImage._;

  const new _(this.text, {required this.style, this.pixelRatio = 4});

  /// The words.
  final String text;

  /// Font, size, weight and colour.
  final TextStyle style;

  /// Image pixels per logical pixel.
  final double pixelRatio;

  /// The laid out text, in logical pixels.
  TextPainter layout() => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();

  @override
  Future<TextImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(TextImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_render());

  Future<ImageInfo> _render() async {
    final painter = layout();
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder)..scale(pixelRatio), Offset.zero);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (painter.width * pixelRatio).ceil().clamp(1, 4096),
      (painter.height * pixelRatio).ceil().clamp(1, 4096),
    );
    picture.dispose();
    painter.dispose();
    return ImageInfo(image: image, scale: pixelRatio);
  }

  @override
  bool operator ==(Object other) =>
      other is TextImage &&
      other.text == text &&
      other.style == style &&
      other.pixelRatio == pixelRatio;

  @override
  int get hashCode => Object.hash(text, style, pixelRatio);
}
