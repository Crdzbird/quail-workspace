import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/export_demo.dart';

final QuailCode _code = QuailCode(
  data: 'https://pub.dev/packages/quail',
  style: QrPresets.named('rounded plum').style,
  brushes: QrPresets.named('rounded plum').brushes,
  logo: QuailLogo.forContent('https://pub.dev/packages/quail'),
);

/// State of [ExportDemo].
final class ExportDemoState extends State<ExportDemo> {
  String _status = '';
  String? _svg;

  Future<void> _export() async {
    final svg = await codeSvg(_code, title: 'quail on pub.dev');
    final pdf = await codePdf(_code, title: 'quail on pub.dev');
    if (mounted) {
      setState(() {
        _svg = svg;
        _status =
            'SVG ${(svg.length / 1024).toStringAsFixed(1)} KB, '
            'PDF ${(pdf.length / 1024).toStringAsFixed(1)} KB';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final svg = _svg;
    return Row(
      children: [
        SizedBox.square(dimension: 140, child: _code),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilledButton(
              onPressed: () => unawaited(_export()),
              child: const Text('Export SVG and PDF'),
            ),
            if (svg != null)
              TextButton(
                onPressed: () =>
                    unawaited(Clipboard.setData(ClipboardData(text: svg))),
                child: const Text('Copy the SVG'),
              ),
            Text(_status),
          ],
        ),
      ],
    );
  }
}
