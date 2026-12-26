import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/shares_demo.dart';
import 'package:quail_trust/quail_trust.dart';

const String _message = 'Safe 3: 31-18-44, behind the blue painting';

/// State of [SharesDemo].
final class SharesDemoState extends State<SharesDemo> {
  final List<String> _shares = shareSecret(_message, threshold: 3, count: 5);
  final Set<int> _picked = {};

  void _toggle(int i) =>
      setState(() => _picked.contains(i) ? _picked.remove(i) : _picked.add(i));

  String _verdict() {
    final r = combineShares([for (final i in _picked) _shares[i]]);
    return switch (r.status) {
      QrShareStatus.restored => 'Restored from ${_picked.length}: ${r.payload}',
      _ =>
        '${_picked.length} of 3 picked: these codes reveal nothing about '
            'the message yet.',
    };
  }

  Widget _card(int i) => SizedBox(
    width: 132,
    child: Card(
      color: _picked.contains(i) ? Colors.amber.shade100 : null,
      child: InkWell(
        onTap: () => _toggle(i),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              SizedBox.square(
                dimension: 112,
                child: QuailCode(data: _shares[i]),
              ),
              const SizedBox(height: 4),
              Text('Share ${i + 1} of 5'),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (var i = 0; i < 5; i++) _card(i)],
      ),
      const SizedBox(height: 8),
      Text(_verdict()),
    ],
  );
}
