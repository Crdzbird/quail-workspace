import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

Widget _micro(String data) {
  final version = encodeMicro(data).version;
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(dimension: 96, child: QuailMicroCode(data: data)),
      Text('M$version: $data', style: const TextStyle(fontSize: 11)),
    ],
  );
}

/// Micro QR codes from M1 to M4, next to a full QR code of the same link.
Widget microDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  crossAxisAlignment: WrapCrossAlignment.end,
  children: [
    _micro('123'),
    _micro('AC-42'),
    _micro('quail'),
    _micro('q.example/a'),
    const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(dimension: 96, child: QuailCode(data: 'q.example/a')),
        Text('QR: q.example/a', style: TextStyle(fontSize: 11)),
      ],
    ),
  ],
);
