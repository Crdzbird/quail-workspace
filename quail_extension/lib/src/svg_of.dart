import 'package:quail/quail.dart';

/// The SVG of [data] drawn with [look]. Exports have no gradients yet, so
/// a gradient look is written in its first colour.
String svgOf(String data, QrRandomLook look) {
  final code = QrEncoder(options: look.encodeOptions).encode(data);
  final c = look.colors;
  return QrRenderer(style: look.style)
      .geometry(code)
      .toSvg(
        QrExportOptions(
          foreground: c.fills.first,
          fills: {
            for (final role in [
              LayerRole.finderFrame,
              LayerRole.finderBall,
              LayerRole.alignmentFrame,
              LayerRole.alignmentBall,
            ])
              role: c.eyes,
          },
          background: c.background,
          palette: c.mode == QrFillMode.palette ? c.fills : const [],
          title: data,
        ),
      );
}
