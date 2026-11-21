import 'package:material_ui/material_ui.dart';

/// A labelled menu pinning one part of a random look to one of [values],
/// or leaving it free with "any" (null).
Widget pinMenu<T extends Enum>(
  String label,
  List<T> values,
  T? current,
  ValueChanged<T?> onChanged,
) => Wrap(
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    Text('$label '),
    DropdownButton<T?>(
      value: current,
      onChanged: onChanged,
      items: [
        const DropdownMenuItem(child: Text('any')),
        for (final v in values) DropdownMenuItem(value: v, child: Text(v.name)),
      ],
    ),
  ],
);
