import 'dart:ui' as ui;

/// What the brand kit reads from a logo (ADR 0052): its visible colours,
/// sampled on a grid, and how much of its visible bounding box it fills.
typedef LogoSample = ({List<ui.Color> colors, double fill, double aspect});

/// Samples [image] on a grid of at most [grid] by [grid] points.
Future<LogoSample> sampleLogo(ui.Image image, {int grid = 64}) async {
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  final px = data!.buffer.asUint8List();
  final colors = <ui.Color>[];
  var (minX, minY, maxX, maxY) = (image.width, image.height, -1, -1);
  var inked = 0;
  final stepX = (image.width / grid).ceil();
  final stepY = (image.height / grid).ceil();
  for (var y = 0; y < image.height; y += stepY) {
    for (var x = 0; x < image.width; x += stepX) {
      final i = 4 * (y * image.width + x);
      if (px[i + 3] < 128) {
        continue;
      }
      inked++;
      colors.add(ui.Color.fromARGB(255, px[i], px[i + 1], px[i + 2]));
      (minX, minY) = (x < minX ? x : minX, y < minY ? y : minY);
      (maxX, maxY) = (x > maxX ? x : maxX, y > maxY ? y : maxY);
    }
  }
  final boxW = maxX < minX ? 0 : (maxX - minX) ~/ stepX + 1;
  final boxH = maxY < minY ? 0 : (maxY - minY) ~/ stepY + 1;
  return (
    colors: colors,
    fill: boxW * boxH == 0 ? 0.0 : inked / (boxW * boxH),
    aspect: image.height / image.width,
  );
}
