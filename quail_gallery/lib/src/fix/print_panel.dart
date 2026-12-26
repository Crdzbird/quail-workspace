import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// How large to print a code for a scanning distance (ADR 0033).
final class PrintPanel extends StatefulWidget {
  /// Creates the panel for a code [modules] wide with its quiet zone.
  const factory({required double modules, Key? key}) = PrintPanel._;

  const new _({required this.modules, super.key});

  /// Width of the code in modules, quiet zone included.
  final double modules;

  @override
  State<PrintPanel> createState() => PrintPanelState();
}

/// State of [PrintPanel]: the chosen distance.
final class PrintPanelState extends State<PrintPanel> {
  double _distance = 300;

  String _cm(double mm) => '${(mm / 10).toStringAsFixed(1)} cm';

  @override
  Widget build(BuildContext context) {
    const check = QrPrintCheck(printDpi: 300);
    final width = check.minimumWidth(widget.modules, distance: _distance);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Print size for a phone at ${_cm(_distance)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Slider(
          value: _distance,
          min: 100,
          max: 3000,
          divisions: 58,
          label: _cm(_distance),
          onChanged: (v) => setState(() => _distance = v),
        ),
        Text(
          'A ${widget.modules.round()}-module code needs at least '
          '${_cm(width)} on paper (3 camera pixels per module, 720p, '
          '70 degree lens, 300 dpi printer). Above '
          '${_cm(check.maximumWidth(distance: _distance))} it no longer '
          'fits the frame from here.',
        ),
        const SizedBox(height: 8),
        for (final side in [20.0, 30.0, 50.0, 100.0])
          Text(
            'Printed ${_cm(side)} wide: reads from up to '
            '${_cm(check.maximumDistance(widget.modules, width: side))} away',
          ),
      ],
    );
  }
}
