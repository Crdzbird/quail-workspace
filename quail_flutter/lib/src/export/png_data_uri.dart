import 'dart:convert';
import 'dart:ui' as ui;

/// [image] as a `data:image/png;base64,` URI.
Future<String> pngDataUri(ui.Image image) async {
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return 'data:image/png;base64,${base64Encode(png!.buffer.asUint8List())}';
}
