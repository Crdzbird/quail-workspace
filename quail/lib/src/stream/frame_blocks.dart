import 'package:quail/src/stream/stream_random.dart';

/// The blocks, in ascending order, that the frame with [seed] of stream
/// [streamId] XORs together (ADR 0076): a degree drawn from [cdf], the
/// cumulative robust soliton distribution of [k] blocks, then that many
/// distinct blocks drawn uniformly.
List<int> frameBlocks(int seed, int streamId, int k, List<double> cdf) {
  final random = StreamRandom(seed ^ (streamId * 0x10001));
  final u = random.unit();
  var degree = 1;
  while (degree < k && cdf[degree - 1] <= u) {
    degree++;
  }
  final picked = <int>{};
  while (picked.length < degree) {
    picked.add(random.below(k));
  }
  return picked.toList()..sort();
}
