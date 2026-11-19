import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Resolves an [ImageProvider] to a [ui.Image] and reports it once ready.
final class ImageResolver {
  /// Creates a resolver that calls [onImage] for each new frame.
  factory(void Function(ui.Image image) onImage) = ImageResolver._;

  new _(this.onImage);

  /// Called with the decoded image.
  final void Function(ui.Image image) onImage;

  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageProvider? _provider;

  /// Starts resolving [provider] unless it is already being resolved.
  void resolve(ImageProvider? provider, ImageConfiguration configuration) {
    if (provider == _provider) {
      return;
    }
    dispose();
    _provider = provider;
    if (provider == null) {
      return;
    }
    final listener = ImageStreamListener((info, _) => onImage(info.image));
    _stream = provider.resolve(configuration)..addListener(listener);
    _listener = listener;
  }

  /// Stops listening.
  void dispose() {
    final listener = _listener;
    if (listener != null) {
      _stream?.removeListener(listener);
    }
    _stream = null;
    _listener = null;
    _provider = null;
  }
}
