import 'package:quail_gallery/src/speed/speed_result.dart';
import 'package:quail_gallery/src/speed/speed_tasks.dart';

/// Times every task of the speed page for about [budget] each.
List<SpeedResult> measureSpeed(Duration budget) => [
  for (final MapEntry(key: task, value: run) in speedTasks().entries)
    _measure(task, run, budget),
];

SpeedResult _measure(String task, void Function() run, Duration budget) {
  run();
  final micros = <int>[];
  final total = Stopwatch()..start();
  while (micros.length < 5 || total.elapsed < budget) {
    final watch = Stopwatch()..start();
    run();
    micros.add(watch.elapsedMicroseconds);
  }
  micros.sort();
  return (task: task, micros: micros[micros.length ~/ 2], runs: micros.length);
}
