import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';

/// The page's controls: re-roll, the logo switch, [pins] and the Dart
/// [snippet] for the code shown.
Widget randomControls({
  required VoidCallback onReroll,
  required bool logo,
  required ValueChanged<bool> onLogo,
  required List<Widget> pins,
  required String snippet,
}) => SizedBox(
  width: 400,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          FilledButton(onPressed: onReroll, child: const Text('Re-roll')),
          const SizedBox(width: 12),
          const Text('logo'),
          Switch(value: logo, onChanged: onLogo),
        ],
      ),
      ...pins,
      SelectableText(
        snippet,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
      ),
    ],
  ),
);

/// The code of [look] drawn by [code], its seed, verdict and badge.
Widget lookPanel(QrRandomLook look, QuailCode code) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox(width: 280, height: 280, child: code),
    Text('seed ${look.seed}, ${look.report.verdict.name}'),
    CodeCheck(code: code, size: 280),
  ],
);

/// A menu pinning the outline to one of `pinOutlines` by name, or "any".
Widget outlineMenu(
  List<String> names,
  String? current,
  ValueChanged<String?> onChanged,
) => Wrap(
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    const Text('outline '),
    DropdownButton<String?>(
      value: current,
      onChanged: onChanged,
      items: [
        const DropdownMenuItem(child: Text('any')),
        for (final n in names) DropdownMenuItem(value: n, child: Text(n)),
      ],
    ),
  ],
);
