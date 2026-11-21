import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/qr_background_shape.dart';
import 'package:quail/src/api/qr_color.dart';

/// Colours and metadata for SVG and PDF export (R7, R12).
final class QrExportOptions {
  /// Creates options. Layers missing from [fills] use [foreground].
  const factory({
    QrColor foreground,
    Map<LayerRole, QrColor> fills,
    QrColor background,
    double backgroundRadius,
    QrBackgroundShape backgroundShape,
    int widthPx,
    int modulePoints,
    String title,
    String description,
    List<QrColor> palette,
  }) = QrExportOptions._;

  const new _({
    this.foreground = QrColor.black,
    this.fills = const {},
    this.background = QrColor.white,
    this.backgroundRadius = 0,
    this.backgroundShape = QrBackgroundShape.outline,
    this.widthPx = 0,
    this.modulePoints = 8,
    this.title = '',
    this.description = '',
    this.palette = const [],
  });

  /// Default fill of every layer.
  final QrColor foreground;

  /// Fill per layer role, overriding [foreground].
  final Map<LayerRole, QrColor> fills;

  /// Background; transparent means none.
  final QrColor background;

  /// Background corner radius in modules.
  final double backgroundRadius;

  /// Whether the background fills the code's outline or the rectangle.
  final QrBackgroundShape backgroundShape;

  /// SVG width attribute in pixels; 0 omits it.
  final int widthPx;

  /// PDF module size in points, 1 to 72.
  final int modulePoints;

  /// Accessible name (SVG title and aria-label, PDF title).
  final String title;

  /// Longer description (SVG desc).
  final String description;

  /// The fill of [role].
  QrColor fillOf(LayerRole role) => fills[role] ?? foreground;

  /// Palette colours (ADR 0025), up to 16: layers built with a palette
  /// colour each module with entry `slot % length`; empty keeps [fills].
  final List<QrColor> palette;
}
