import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/color_in_demo.dart';
import 'package:quail_gallery/src/features/color_in_photo.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';

const Set<(int, int)> _skip = {(10, 12), (14, 20), (23, 9)};

/// State of [ColorInDemo].
final class ColorInDemoState extends State<ColorInDemo> {
  final QrColorInPage _page = QrColorInPage(
    code: const QrEncoder().encode('https://example.com/colour-in'),
  );
  late final FrameView _blank = colorInPhoto(_page, skip: _all());
  late final FrameView _coloured = colorInPhoto(_page, skip: _skip);
  String? _verdict;

  Set<(int, int)> _all() => {
    for (var y = 0; y < _page.size; y++)
      for (var x = 0; x < _page.size; x++) (x, y),
  };

  void _check() {
    final c = checkColoring(_coloured, _page);
    final cells = c.missed.map((p) => '(${p.$1}, ${p.$2})').join(', ');
    setState(
      () => _verdict =
          '${c.reads ? 'Reads: ${c.text}' : 'Does not read yet'}\n'
          '${c.missed.length} cells still to colour: $cells\n'
          '${c.stray.length} cells coloured by mistake',
    );
  }

  Widget _view(FrameView photo, String label) => Column(
    children: [
      CustomPaint(
        size: const Size.square(170),
        painter: GrayPainter(photo, step: 2),
      ),
      Text(label),
    ],
  );

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      _view(_blank, 'The page, ${_page.toColor} cells to colour'),
      _view(_coloured, 'Coloured, three cells missed'),
      SizedBox(
        width: 300,
        child: switch (_verdict) {
          final v? => Text(v),
          null => TextButton(
            onPressed: _check,
            child: const Text('Check the coloured page'),
          ),
        },
      ),
    ],
  );
}
