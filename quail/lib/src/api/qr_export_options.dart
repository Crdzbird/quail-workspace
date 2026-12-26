import 'package:quail/src/api/items_key.dart';
import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/qr_background_shape.dart';
import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/api/qr_linear_gradient.dart';

/// Colours and metadata for SVG and PDF export (R7, R12).
final class QrExportOptions with KeyedValue {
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
    QrLinearGradient? gradient,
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
    this.gradient,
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
  QrColor fillOf(LayerRole role) =>
      fills[role] ??
      (role == LayerRole.decorationEdge ? fills[LayerRole.decoration] : null) ??
      foreground;

  /// Palette colours (ADR 0025), up to 16: layers built with a palette
  /// colour each module with entry `slot % length`; empty keeps [fills].
  final List<QrColor> palette;

  /// A linear gradient (ADR 0028) for every layer missing from [fills],
  /// in place of [foreground]; palette layers keep [palette] when it is
  /// set. The SVG draws the gradient; the PDF fills those layers with its
  /// first colour.
  final QrLinearGradient? gradient;

  @override
  Object get valueKey => (
    foreground,
    ItemsKey(fills.entries.map((e) => (e.key, e.value)), unordered: true),
    background,
    backgroundRadius,
    backgroundShape,
    widthPx,
    modulePoints,
    title,
    description,
    ItemsKey(palette),
    gradient,
  );
}
