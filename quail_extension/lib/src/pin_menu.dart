import 'package:material_ui/material_ui.dart';

/// A compact menu pinning one part of the look to one of [names], or
/// leaving it free with "any" (null).
Widget pinMenu(
  String label,
  List<String> names,
  String? current,
  ValueChanged<String?> onChanged,
) => Wrap(
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    Text('$label ', style: const TextStyle(fontSize: 12)),
    DropdownButton<String?>(
      value: current,
      isDense: true,
      onChanged: onChanged,
      items: [
        const DropdownMenuItem(child: Text('any')),
        for (final n in names) DropdownMenuItem(value: n, child: Text(n)),
      ],
    ),
  ],
);
