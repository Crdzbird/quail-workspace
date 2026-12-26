import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/backup_demo.dart';
import 'package:quail_gallery/src/features/backup_restore.dart';

final Uint8List _file = utf8.encode(
  List.generate(
    24,
    (i) => 'Recovery word ${i + 1}: keep this sheet somewhere dry.',
  ).join('\n'),
);

/// State of [BackupDemo].
final class BackupDemoState extends State<BackupDemo> {
  final QrPaperBackup _backup = QrPaperBackup.of(
    _file,
    chunkSize: 120,
    perPage: 4,
    groupPages: 2,
  );
  String? _result;

  Widget _page(int p) => Card(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Text(
            'page ${p + 1}, ${_backup.layout.isParity(p) ? 'parity' : 'data'}',
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 120,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var s = 0; s < _backup.layout.codesOn(p); s++)
                  SizedBox.square(
                    dimension: 58,
                    child: QuailSymbol(code: _backup.qrCode(p, s)),
                  ),
              ],
            ),
          ),
        ],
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
        children: [for (var p = 0; p < _backup.pages; p++) _page(p)],
      ),
      const SizedBox(height: 8),
      switch (_result) {
        final r? => Text(r),
        null => TextButton(
          onPressed: () =>
              setState(() => _result = restoreBackup(_backup, _file, 1)),
          child: const Text('Lose page 2 and restore from the rest'),
        ),
      },
    ],
  );
}
