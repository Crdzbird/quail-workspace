import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:quail_flutter/src/icons/draw_icon.dart';
import 'package:quail_flutter/src/icons/qr_icon.dart';

/// [icon] drawn in black, [size] pixels square, transparent around its
/// strokes (ADR 0040).
@immutable
final class IconImage extends ImageProvider<IconImage> {
  /// Creates the image of [icon].
  const factory(QrIcon icon, {int size}) = IconImage._;

  const new _(this.icon, {this.size = 256});

  /// The icon.
  final QrIcon icon;

  /// Width and height in pixels.
  final int size;

  @override
  Future<IconImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(IconImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_render());

  Future<ImageInfo> _render() async {
    final recorder = ui.PictureRecorder();
    drawIcon(Canvas(recorder), icon, size.toDouble());
    final picture = recorder.endRecording();
    final image = await picture.toImage(size, size);
    picture.dispose();
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) =>
      other is IconImage && other.icon == icon && other.size == size;

  @override
  int get hashCode => Object.hash(icon, size);
}
