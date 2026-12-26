import 'package:quail/quail.dart';

/// [placed] shrunk to at most [maxWidth] modules wide on a symbol of [size]
/// modules, snapped so its padded box ends on module edges (ADR 0031).
QrLogo shrinkOnGrid(QrLogo placed, double maxWidth, int size) {
  var whole = (maxWidth + 2 * placed.padding).floor();
  if ((size - whole).isOdd) {
    whole--;
  }
  final snapped = whole - 2 * placed.padding;
  final width = snapped > 0 ? snapped : maxWidth;
  return placed.resized(width, width * placed.height / placed.width);
}
