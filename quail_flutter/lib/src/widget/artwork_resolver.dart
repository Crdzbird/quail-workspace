import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/artwork_cells.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

/// Measures the artwork of a logo image once per image and box shape and
/// reports it (ADR 0031).
final class ArtworkResolver {
  /// Creates a resolver that calls [onArtwork] with each new measurement.
  factory(void Function() onArtwork) = ArtworkResolver._;

  new _(this.onArtwork);

  /// Called when [cells] changed.
  final void Function() onArtwork;

  ui.Image? _image;
  double? _aspect;
  ImageProvider? _provider;
  ui.Image? _seen;
  ui.Image? _stale;

  /// Where the current image shows, or null before it is measured.
  LogoArtwork? cells;

  /// The pending measurement, if any; tests wait for it.
  Future<void>? pending;

  /// Measures [image] for [logo] unless it was already measured. A new
  /// logo image drops the old measurement, and the old image is not
  /// measured for it.
  void measure(ui.Image? image, QuailLogo? logo) {
    if (logo?.image != _provider) {
      _provider = logo?.image;
      _stale = _seen;
      _image = null;
      cells = null;
    }
    _seen = image;
    if (image == null ||
        logo == null ||
        !logo.followArtwork ||
        identical(image, _stale)) {
      return;
    }
    final aspect = logoAspect(logo.spec);
    if (identical(image, _image) && aspect == _aspect) {
      return;
    }
    _image = image;
    _aspect = aspect;
    pending = _run(image, aspect);
  }

  Future<void> _run(ui.Image image, double aspect) async {
    final measured = await artworkCells(image, aspect: aspect);
    if (identical(image, _image) && aspect == _aspect) {
      cells = measured;
      onArtwork();
    }
  }

  /// The spec of [logo] with the measured artwork when it follows it.
  QrLogo? specOf(QuailLogo? logo) => switch (logo) {
    null => null,
    final l when l.followArtwork && cells != null => l.spec.withArtwork(cells),
    final l => l.spec,
  };
}
