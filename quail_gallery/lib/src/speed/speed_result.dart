/// How long one call of a task takes on this device: the median over batches
/// of calls, in microseconds.
typedef SpeedResult = ({String task, double micros});

/// [micros] in the unit that reads best.
String speedLabel(double micros) => micros >= 1000
    ? '${(micros / 1000).toStringAsFixed(1)} ms'
    : '${micros.toStringAsFixed(micros < 100 ? 1 : 0)} us';
