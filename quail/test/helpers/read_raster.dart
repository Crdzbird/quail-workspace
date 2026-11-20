import 'package:quail/quail.dart';

/// The text the quail reader reads from [raster], or null.
String? readRaster(QrRaster raster) {
  final scan = decodeFrame(
    FrameView(pixels: raster.gray, width: raster.width, height: raster.height),
  );
  for (final r in scan.results) {
    if (r.isValid) {
      return r.text;
    }
  }
  return null;
}
