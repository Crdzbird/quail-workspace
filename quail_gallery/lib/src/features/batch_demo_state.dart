import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/batch_demo.dart';

const List<String> _sheet = [
  'SKU-1042',
  'SKU-2210',
  'SKU-1042',
  'TICKET,ROW "B"',
  'SKU-2210',
  'SKU-1042',
];

/// State of [BatchDemo].
final class BatchDemoState extends State<BatchDemo> {
  final QrBatch _batch = QrBatch();
  bool _busy = false;

  Future<void> _scanSheet() async {
    setState(() => _busy = true);
    for (final text in _sheet) {
      final png = await codePng(QuailCode(data: text), size: 240);
      final frame = await decodeImageBytes(png);
      decodeFrame(frame).results.forEach(_batch.add);
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          FilledButton(
            onPressed: _busy ? null : () => unawaited(_scanSheet()),
            child: Text('Read ${_sheet.length} codes'),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: () => setState(_batch.clear),
            child: const Text('Clear'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      for (final e in _batch.entries) Text('${e.count} x  ${e.text}'),
      if (_batch.length > 0)
        SelectableText(
          _batch.toCsv(),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
    ],
  );
}
