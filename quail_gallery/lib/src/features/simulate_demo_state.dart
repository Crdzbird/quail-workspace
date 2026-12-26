import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/simulate_demo.dart';

const String _text = 'https://example.com/ticket/0042';

String _limit(QrSimulation s, QrCondition c) => switch (s.limitOf(c)) {
  final l? => '$l ${c.unit}',
  null => 'fails at once',
};

/// State of [SimulateDemo].
final class SimulateDemoState extends State<SimulateDemo> {
  List<(String, QrSimulation)>? _runs;

  void _run() {
    final code = const QrEncoder().encode(_text);
    final dots = QrPresets.named('dots midnight').style;
    setState(
      () => _runs = [
        ('plain', simulateScan(code, _text)),
        ('dots', simulateScan(code, _text, renderer: QrRenderer(style: dots))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final runs = _runs;
    if (runs == null) {
      return OutlinedButton(
        onPressed: _run,
        child: const Text('Simulate a phone camera'),
      );
    }
    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(
          children: [
            const Text('condition  '),
            for (final (name, _) in runs) Text('$name  '),
          ],
        ),
        for (final c in QrCondition.values)
          TableRow(
            children: [
              Text('${c.name}  '),
              for (final (_, sim) in runs) Text('${_limit(sim, c)}  '),
            ],
          ),
      ],
    );
  }
}
