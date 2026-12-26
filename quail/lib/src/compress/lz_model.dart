import 'dart:math' as math;

import 'package:quail/src/compress/bit_model.dart';

/// The adaptive probabilities of the compressed format (ADR 0068), with
/// the literal trees primed from the byte counts of a dictionary.
final class LzModel {
  /// A model primed on [dictionary].
  factory(List<int> dictionary) = LzModel._;

  new _(List<int> dictionary) {
    final ones = List.filled(literal.length, 0);
    final seen = List.filled(literal.length, 0);
    for (var i = 0; i < dictionary.length; i++) {
      final base = literalBase(i == 0 ? 0 : dictionary[i - 1]);
      var node = 1;
      for (var b = 7; b >= 0; b--) {
        final bit = dictionary[i] >> b & 1;
        seen[base + node]++;
        ones[base + node] += bit;
        node = node * 2 + bit;
      }
    }
    for (var i = 0; i < literal.length; i++) {
      final zero = (seen[i] - ones[i] + 1) * probabilityTotal ~/ (seen[i] + 2);
      literal[i] = math.max(31, math.min(probabilityTotal - 31, zero));
    }
  }

  /// Whether the next step is a match, by whether the last one was.
  final List<int> match = List.filled(2, evenOdds);

  /// Literal bit trees, one for each class of the previous byte.
  final List<int> literal = List.filled(byteClasses * 256, evenOdds);

  /// The match length bit tree.
  final List<int> length = List.filled(1 << lengthBits, evenOdds);

  /// Where the literal tree after [previous] starts in [literal].
  static int literalBase(int previous) => byteClass(previous) * 256;
}
