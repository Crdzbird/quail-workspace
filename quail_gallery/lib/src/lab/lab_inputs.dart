import 'package:material_ui/material_ui.dart';

/// A labelled slider from [min] to [max] in [divisions] steps.
Widget labSlider(
  String label,
  double value,
  double min,
  double max,
  int divisions,
  ValueChanged<double> onChanged,
) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox(width: 150, child: Text('$label ${value.toStringAsFixed(2)}')),
    SizedBox(
      width: 220,
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        label: value.toStringAsFixed(2),
        onChanged: onChanged,
      ),
    ),
  ],
);

/// A labelled switch.
Widget labSwitch(String label, bool value, ValueChanged<bool> onChanged) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox(width: 150, child: Text(label)),
    Switch(value: value, onChanged: onChanged),
  ],
);

/// A labelled menu over [values], each shown by [name].
Widget labMenu<T>(
  String label,
  List<T> values,
  T current,
  String Function(T value) name,
  ValueChanged<T> onChanged,
) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox(width: 150, child: Text(label)),
    DropdownButton<T>(
      key: Key('lab $label'),
      value: current,
      onChanged: (v) => onChanged(v as T),
      items: [
        for (final v in values)
          DropdownMenuItem(value: v, child: Text(name(v))),
      ],
    ),
  ],
);
