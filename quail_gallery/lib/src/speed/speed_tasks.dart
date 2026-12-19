import 'package:quail/quail.dart';
import 'package:quail_gallery/src/speed/speed_frames.dart';

const _url = 'https://example.com/menu?table=12';

const _dots = QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9));

const _rosette = QrStyle(pattern: QrPattern(style: QrPatternStyle.rosette));

/// What the speed page times, from a menu link to the largest symbol.
Map<String, void Function()> speedTasks() {
  final long = 'abcdefghijklmnopqrstuvwxyz' * 80;
  final small = const QrEncoder().encode(_url);
  final large = const QrEncoder().encode(long);
  const dots = QrRenderer(style: _dots);
  final geometry = dots.geometry(small);
  final code = frameWith(dots.geometry(small).rasterize(8));
  final empty = frameWith(null);
  return {
    'Encode a link': () => const QrEncoder().encode(_url),
    'Encode 2,080 letters': () => const QrEncoder().encode(long),
    'Dots, link': () => dots.geometry(small),
    'Dots, 2,080 letters': () => dots.geometry(large),
    'Rosette, link': () => const QrRenderer(style: _rosette).geometry(small),
    'SVG, link': geometry.toSvg,
    'Pixels, 8 per module': () => geometry.rasterize(8),
    'Scannability check': () =>
        const QrAnalyzer(style: _dots).analyze(small, geometry: geometry),
    'Random scannable look': () => const QrRandomizer().look(_url, seed: 7),
    'Read a 720p frame': () => decodeFrame(code),
    'Empty 720p frame': () => decodeFrame(empty),
    'Empty 720p frame, styled codes': () =>
        decodeFrame(empty, pipeline: QrReadPipeline.styled),
  };
}
