import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/read_raster.dart';

LogoArtwork _left(int side) => LogoArtwork(
  width: side,
  height: side,
  cells: Uint8List.fromList(
    List.generate(side * side, (i) => i % side < side ~/ 2 ? 1 : 0),
  ),
);

int _count(Uint8List mask) => mask.fold(0, (n, m) => n + m);

Future<void> main() async {
  await useCore();
  const text = 'https://example.com/logo/artwork';
  final code = const QrEncoder(
    options: EncodeOptions(ecc: EccLevel.high, minVersion: 6, maxVersion: 6),
  ).encode(text);

  test('cells come from the alpha of RGBA pixels', () {
    final rgba = Uint8List.fromList([0, 0, 0, 0, 9, 9, 9, 30, 1, 1, 1, 23]);
    final art = LogoArtwork.fromRgba(rgba, width: 3, height: 1);
    expect(art.cells, [0, 1, 0]);
    expect(
      LogoArtwork.fromRgba(rgba, width: 3, height: 1, threshold: 20).cells,
      [0, 1, 1],
    );
    expect(art, LogoArtwork.fromRgba(rgba, width: 3, height: 1));
    expect(
      art.hashCode,
      LogoArtwork.fromRgba(rgba, width: 3, height: 1).hashCode,
    );
    expect(
      () => LogoArtwork(width: 0, height: 1, cells: Uint8List(0)),
      throwsArgumentError,
    );
    expect(
      () => LogoArtwork(width: 2, height: 2, cells: Uint8List(3)),
      throwsArgumentError,
    );
  });

  test('the code wraps the artwork and still reads', () {
    const box = QrLogo(width: 9, height: 9);
    final art = box.withArtwork(_left(32));
    final whole = solveLogo(code, box);
    final wrapped = solveLogo(code, art);
    expect(wrapped.fits, isTrue);
    expect(_count(wrapped.hidden), lessThan(_count(whole.hidden)));
    expect(wrapped.maxWidth, greaterThan(whole.maxWidth));
    final raster = const QrRenderer()
        .geometry(code, hidden: wrapped.hidden)
        .rasterize(5);
    expect(readRaster(raster), text);
  });

  test('withArtwork keeps every other setting', () {
    final cells = _left(4);
    final share = const QrLogo.share(
      0.2,
      aspect: 0.5,
      shape: LogoShape.circle,
      padding: 1,
    ).withArtwork(cells);
    expect(share.share, 0.2);
    expect(share.height, 0.5);
    expect(share.shape, LogoShape.circle);
    expect(share.artwork, cells);
    expect(share.forSymbol(41).artwork, cells);
    final placed = const QrLogo(
      width: 5,
      height: 4,
      centerX: 12,
      budget: 0.25,
    ).withArtwork(cells);
    expect(placed.centerX, 12);
    expect(placed.budget, 0.25);
    expect(placed.withArtwork(null).artwork, isNull);
  });
}
