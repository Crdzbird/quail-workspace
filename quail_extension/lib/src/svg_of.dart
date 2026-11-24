import 'package:quail/quail.dart';

/// The SVG of [data] drawn with [look], in its colours, gradients included
/// (ADR 0028).
String svgOf(String data, QrRandomLook look) {
  final code = QrEncoder(options: look.encodeOptions).encode(data);
  return QrRenderer(style: look.style)
      .geometry(code)
      .toSvg(look.exportOptions(title: data));
}
