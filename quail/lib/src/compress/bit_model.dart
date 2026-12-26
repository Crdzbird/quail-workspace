/// Probabilities are out of this total (ADR 0068).
const int probabilityTotal = 2048;

/// Shortest match worth coding.
const int minMatch = 3;

/// Bits of the match length tree: lengths [minMatch] to [minMatch] + 31.
const int lengthBits = 5;

/// A probability of zero that starts at even odds.
const int evenOdds = probabilityTotal ~/ 2;

/// Moves probability [i] of [probs] towards [bit].
void adapt(List<int> probs, int i, int bit) {
  final p = probs[i];
  probs[i] = bit == 0 ? p + ((probabilityTotal - p) >> 4) : p - (p >> 4);
}

/// The class of a previous byte, the context of the next literal: other,
/// digit, small letter, capital, or space and line breaks.
int byteClass(int byte) => switch (byte) {
  >= 0x30 && <= 0x39 => 1,
  >= 0x61 && <= 0x7A => 2,
  >= 0x41 && <= 0x5A => 3,
  0x20 || 0x0A || 0x0D => 4,
  _ => 0,
};

/// Number of byte classes.
const int byteClasses = 5;
