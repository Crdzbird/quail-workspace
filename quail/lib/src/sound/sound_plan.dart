/// The pilot tone that starts a sound twin, in hertz (ADR 0090).
const double pilotHz = 1000;

/// How long the pilot lasts, in seconds.
const double pilotSeconds = 0.2;

/// How long each symbol lasts, in seconds.
const double symbolSeconds = 0.02;

/// Where a symbol's analysis window starts, in seconds from its start,
/// after the echo of the symbol before has mostly passed.
const double windowSeconds = 0.007;

/// Spacing of the tones, in hertz; the 10 ms analysis window makes
/// neighbouring tones orthogonal.
const double toneStepHz = 100;

/// The lowest tones of the four banks of 16 tones: an even symbol's high
/// and low four bits, then an odd symbol's. Neighbouring symbols use
/// different banks, so the echo of one does not fall on the tones of the
/// next.
const List<double> bankHz = [1500, 3100, 4700, 6300];

/// The bytes after the pilot that fix the symbol timing.
const List<int> syncBytes = [0x0F, 0xF0, 0x5A, 0xA5, 0x3C, 0xC3, 0x96, 0x69];

/// Error correction bytes of the two-byte header.
const int headerParity = 4;

/// The tone, in hertz, of nibble [n] (0 to 15) in the [high] or low bank
/// of symbol number [symbol].
double toneHz(int n, int symbol, {required bool high}) =>
    bankHz[symbol % 2 * 2 + (high ? 0 : 1)] + n * toneStepHz;

/// Error correction bytes for [length] payload bytes by default: at least
/// 8, and enough to correct about one byte in four.
int defaultParity(int length) {
  final t = (length + 2 + 3) ~/ 4;
  return 2 * (t < 4 ? 4 : t);
}
