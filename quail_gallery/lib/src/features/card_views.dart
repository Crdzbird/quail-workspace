import 'dart:ui' as ui;

import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_image.dart';

/// Pixels per millimetre of the card's preview.
const double cardPreviewPxPerMm = 6;

/// Every cell of [card] as printed, at [cardPreviewPxPerMm], so sizes
/// keep their proportions.
Future<List<(QrCardCell, ui.Image)>> cardViews(QrTestCard card) async => [
  for (final cell in card.cells)
    (
      cell,
      await () {
        final p = cardCellPrint(cell, pxPerMm: cardPreviewPxPerMm);
        return grayImage(p.pixels, p.width, p.height);
      }(),
    ),
];
