import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const String _data = 'https://pub.dev/packages/quail';

Widget _code(String caption, QrStyle style) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox.square(
      dimension: 170,
      child: QuailCode(data: _data, style: style),
    ),
    const SizedBox(height: 4),
    Text(caption, style: const TextStyle(fontSize: 11)),
  ],
);

String _percent(double share) => '${(share * 100).toStringAsFixed(1)}%';

/// Classic squares beside the eco look of the same code, with their ink.
Widget ecoDemo() {
  final code = const QrEncoder().encode(_data);
  final eco = ecoCode(code, _data);
  final shape = '${eco.style.data.shape.name} ${eco.style.data.scale}';
  return Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      _code('classic, ink ${_percent(eco.classicInk)}', const QrStyle()),
      _code(
        '$shape, ink ${_percent(eco.ink)}, '
        'saves ${_percent(eco.saving)}, score ${eco.score}',
        eco.style,
      ),
    ],
  );
}
