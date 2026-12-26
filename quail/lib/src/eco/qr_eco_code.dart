import 'package:meta/meta.dart';
import 'package:quail/src/api/qr_style.dart';

/// The result of `ecoCode` (ADR 0065): the style that uses the least ink
/// while staying safe, how much it inks and how much that saves against
/// classic squares.
@immutable
final class QrEcoCode {
  /// Creates a result.
  const factory({
    required QrStyle style,
    required double ink,
    required double classicInk,
    required int score,
    required bool reads,
  }) = QrEcoCode._;

  const new _({
    required this.style,
    required this.ink,
    required this.classicInk,
    required this.score,
    required this.reads,
  });

  /// The chosen style.
  final QrStyle style;

  /// Share of the symbol it inks, 0 to 1.
  final double ink;

  /// Share of the symbol classic full squares ink, 0 to 1.
  final double classicInk;

  /// The analyzer's score of the chosen style, 0 to 100.
  final int score;

  /// Whether quail's reader read the chosen style back.
  final bool reads;

  /// Ink saved against classic squares, as a share of their ink.
  double get saving => 1 - ink / classicInk;
}
