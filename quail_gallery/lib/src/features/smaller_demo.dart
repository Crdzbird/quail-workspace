import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _vcard =
    'BEGIN:VCARD\r\nVERSION:3.0\r\nFN:Ada Quail\r\nTEL:+34 600 000 000\r\n'
    'EMAIL:ada@example.com\r\nORG:Quail Labs\r\nEND:VCARD';

const List<String> _samples = [
  'https://example.com/',
  'tel:+1 (555) 010-4477',
  _vcard,
];

Widget _pair(String text) {
  final s = const QrPayloadOptimizer().optimize(text);
  return Wrap(
    spacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      labelledCode('before: ${s.before.size} modules', QuailCode(data: text)),
      labelledCode('after: ${s.after.size} modules', QuailCode(data: s.text)),
      SizedBox(
        width: 320,
        child: Text(
          [
            ...s.changes,
            if (s.strongerLevel case final l?) 'room for level ${l.name}',
          ].join('\n'),
        ),
      ),
    ],
  );
}

/// Payloads next to their shorter forms with the same meaning.
Widget smallerDemo() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final text in _samples) ...[_pair(text), const SizedBox(height: 16)],
  ],
);
