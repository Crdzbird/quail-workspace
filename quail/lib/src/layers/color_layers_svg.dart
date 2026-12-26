import 'package:quail/src/layers/qr_color_layers.dart';

/// [layers] as an SVG document one unit per module (ADR 0077): a white
/// ground with a [quietZone] of modules and one path per module colour,
/// each row's runs of a colour merged into one rectangle.
String colorLayersSvg(QrColorLayers layers, {int quietZone = 4}) {
  final n = layers.size;
  final side = n + 2 * quietZone;
  final paths = <int, StringBuffer>{};
  for (var y = 0; y < n; y++) {
    var x = 0;
    while (x < n) {
      final c = layers.colorAt(x, y);
      final start = x;
      while (x < n && layers.colorAt(x, y) == c) {
        x++;
      }
      paths
          .putIfAbsent(c, StringBuffer.new)
          .write(
            'M${start + quietZone} ${y + quietZone}'
            'h${x - start}v1h-${x - start}z',
          );
    }
  }
  String hex(int c) => (c & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  final fills = [
    for (final MapEntry(:key, :value) in paths.entries)
      '<path fill="#${hex(key)}" d="$value"/>',
  ];
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $side $side">',
    '<rect width="$side" height="$side" fill="#ffffff"/>',
    ...fills,
    '</svg>',
  ].join();
}
