import 'package:quail/quail.dart';

/// Outlines the popup can pin, by name.
final Map<String, QrSilhouette> popupOutlines = {
  'square': QrSilhouette.square,
  'circle': QrSilhouette.circle,
  'heart': QrSilhouette.heart,
  'star': QrSilhouette.star,
  'shield': QrSilhouette.shield,
  'hexagon': QrSilhouette.polygon(6),
};

T? _named<T extends Enum>(List<T> values, String? name) =>
    name == null ? null : values.byName(name);

/// Options from the popup's pins, given by name; null leaves a part free.
QrRandomOptions popupOptions({
  required bool scannable,
  String? modules,
  String? outline,
  String? colours,
}) {
  final shape = _named(ModuleShape.values, modules);
  final mode = _named(QrFillMode.values, colours);
  final silhouette = outline == null ? null : popupOutlines[outline];
  return QrRandomOptions(
    safety: scannable ? QrRandomSafety.scannable : QrRandomSafety.anything,
    moduleShapes: shape == null ? null : [shape],
    outlines: silhouette == null ? null : [silhouette],
    colors: QrRandomColors(modes: mode == null ? null : [mode]),
  );
}
