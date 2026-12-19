/// How long one task took on this device: the median of its runs in
/// microseconds.
typedef SpeedResult = ({String task, int micros, int runs});

/// [micros] in the unit that reads best.
String speedLabel(int micros) =>
    micros >= 1000 ? '${(micros / 1000).toStringAsFixed(1)} ms' : '$micros us';
