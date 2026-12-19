import 'package:quail_gallery/src/speed/speed_result.dart';
import 'package:quail_gallery/src/speed/speed_tasks.dart';

/// Browsers round their clock to a tenth of a millisecond, so calls are timed
/// in batches that take at least this long.
const int _batchMicros = 2000;

/// Times every task of the speed page for about [budget] each.
List<SpeedResult> measureSpeed(Duration budget) => [
  for (final MapEntry(key: task, value: run) in speedTasks().entries)
    _measure(task, run, budget),
];

int _batch(void Function() run, int calls) {
  final watch = Stopwatch()..start();
  for (var i = 0; i < calls; i++) {
    run();
  }
  return watch.elapsedMicroseconds;
}

SpeedResult _measure(String task, void Function() run, Duration budget) {
  var calls = 1;
  while (_batch(run, calls) < _batchMicros) {
    calls *= 2;
  }
  final micros = <double>[];
  final total = Stopwatch()..start();
  while (micros.length < 5 || total.elapsed < budget) {
    micros.add(_batch(run, calls) / calls);
  }
  micros.sort();
  return (task: task, micros: micros[micros.length ~/ 2]);
}
