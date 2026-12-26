import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/layers/layer_color.dart';
import 'package:quail/src/layers/layer_image.dart';
import 'package:quail/src/layers/layer_sample.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

double _mid(List<double> values) {
  final s = [...values]..sort();
  return (s[(s.length * 0.05).floor()] + s[(s.length * 0.95).floor()]) / 2;
}

/// The three texts of a colour-layered code in [photo] (ADR 0077), or
/// nulls for layers that do not read. The first layer is read as any
/// scanner reads it, in grey; its corners locate the module grid, each
/// module's chroma is sampled at its centre through the homography,
/// split at the middle of its range, and each chroma layer is redrawn
/// as a clean code and read. A grey [photo] gives only the first.
List<String?> readColorLayers(FrameView photo) {
  final gray = photo.format == QrPixelFormat.gray8;
  final luma = gray
      ? photo
      : FrameView(
          pixels: grayOf(photo),
          width: photo.width,
          height: photo.height,
        );
  final first = decodeFrame(
    luma,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  final version = first?.info.version;
  if (first == null || version == null || gray) {
    return [first?.text, null, null];
  }
  final n = version * 4 + 17;
  final h = QrHomography.fromCorners(first.corners);
  final a = h.map(0, 0);
  final b = h.map(1, 0);
  final pitch = ((b.x - a.x).abs() + (b.y - a.y).abs()) / n;
  final radius = (pitch / 6).floor();
  final cb = <double>[];
  final cr = <double>[];
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final p = h.map((x + 0.5) / n, (y + 0.5) / n);
      final (r, g, bl) = rgbAround(photo, p.x, p.y, radius);
      final (u, v) = chromaOf(r, g, bl);
      cb.add(u);
      cr.add(v);
    }
  }
  final (tb, tr) = (_mid(cb), _mid(cr));
  return [
    first.text,
    readModules([for (final u in cb) u < tb], n),
    readModules([for (final v in cr) v < tr], n),
  ];
}
