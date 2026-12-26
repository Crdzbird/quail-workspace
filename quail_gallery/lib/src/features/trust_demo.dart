import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_trust/quail_trust.dart';

final List<int> _seed = List.generate(32, (i) => 255 - i * 5);

Future<List<(String, String, QrTrustResult)>> _cases() async {
  final cafe = await QrSigner.fromSeed(_seed);
  final trust = QrTrust({'Quail Cafe': cafe.publicKey});
  final signed = await cafe.sign('https://example.com/menu');
  final stranger = await (await QrSigner.generate()).sign(
    'https://example.com/menu',
  );
  final changed = signed.replaceFirst('menu', 'pay');
  return [
    for (final (name, text) in [
      ('signed by the cafe', signed),
      ('changed after signing', changed),
      ('signed by a stranger', stranger),
      ('not signed', 'https://example.com/menu'),
    ])
      (name, text, await trust.verify(text)),
  ];
}

Widget _case((String, String, QrTrustResult) c) {
  final (name, text, result) = c;
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(dimension: 150, child: QuailCode(data: text)),
      Text(name, style: const TextStyle(fontSize: 11)),
      Text(
        [result.status.name, ?result.signer].join(': '),
        style: const TextStyle(fontSize: 11),
      ),
    ],
  );
}

/// Signed codes and what a scanner trusting the cafe's key says of each.
Widget trustDemo() => FutureBuilder<List<(String, String, QrTrustResult)>>(
  future: _cases(),
  builder: (_, s) =>
      Wrap(spacing: 16, runSpacing: 16, children: [...?s.data?.map(_case)]),
);
