import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/diff_codes.dart';
import 'package:quail_gallery/src/features/diff_demo.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';

Widget _panel(String caption, Widget picture) => SizedBox(
  width: 180,
  child: Column(
    children: [
      SizedBox.square(dimension: 180, child: picture),
      const SizedBox(height: 4),
      Text(caption),
    ],
  ),
);

/// State of [DiffDemo].
final class DiffDemoState extends State<DiffDemo> {
  final QrCode _v1 = menuCode('https://example.com/menu/v1');
  final QrCode _v2 = menuCode('https://example.com/menu/v2');
  late final QrCodeDiff _diff = QrCodeDiff.of(_v1, _v2);
  (FrameView, QrProofCheck)? _proof;

  void _check() {
    final photo = misprintPhoto(_v2);
    setState(() => _proof = (photo, checkProof(photo, _v2)));
  }

  String _parts() => [
    for (final MapEntry(:key, :value) in _diff.changedParts.entries)
      '$value ${key.name}',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final proof = _proof;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 24,
          runSpacing: 16,
          children: [
            _panel('menu v1', QuailCodeDiff(code: _v1, changed: const [])),
            _panel(
              'menu v2, changes in red',
              QuailCodeDiff(code: _v2, changed: _diff.changed),
            ),
            if (proof != null) ...[
              _panel(
                'photo of the proof',
                CustomPaint(painter: GrayPainter(proof.$1, step: 2)),
              ),
              _panel(
                'misprinted modules',
                QuailCodeDiff(code: _v2, changed: proof.$2.mismatches),
              ),
            ],
          ],
        ),
        Text('${_diff.changed.length} modules changed: ${_parts()}.'),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _check,
          child: const Text('Check a printed proof'),
        ),
        if (proof != null)
          Text(
            'The proof reads "${proof.$2.text}" but differs at '
            '${proof.$2.mismatches.length} modules: '
            '${proof.$2.mismatches.map((m) => '(${m.x}, ${m.y})').join(' ')}.',
          ),
      ],
    );
  }
}
