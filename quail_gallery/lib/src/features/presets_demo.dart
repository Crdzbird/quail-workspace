import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// All fifty presets.
Widget presetsDemo() => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    for (final p in QrPresets.all)
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 104,
            child: p.code('https://example.com/${p.name.length}'),
          ),
          const SizedBox(height: 2),
          Text(p.name, style: const TextStyle(fontSize: 11)),
        ],
      ),
  ],
);
