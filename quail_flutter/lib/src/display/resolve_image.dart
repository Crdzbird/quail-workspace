import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// The first frame of [provider], or null when there is no provider.
Future<ui.Image?> resolveImage(ImageProvider? provider) {
  if (provider == null) {
    return Future.value();
  }
  final done = Completer<ui.Image?>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      stream.removeListener(listener);
      done.complete(info.image);
    },
    onError: (error, stack) {
      stream.removeListener(listener);
      done.completeError(error, stack);
    },
  );
  stream.addListener(listener);
  return done.future;
}
