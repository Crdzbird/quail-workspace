import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';

/// A frame source that can also show its preview (ADR 0019).
abstract interface class PreviewSource implements FrameSource {
  /// How frames map to the preview; null until the source has started.
  ValueListenable<PreviewGeometry?> get geometry;

  /// The upright preview, filling a box of `geometry.upright` size.
  Widget buildPreview(BuildContext context);
}
