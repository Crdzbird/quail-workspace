import 'package:meta/meta.dart';
import 'package:quail_trust/src/qr_copy_verdict.dart';

/// The result of `checkCopy` (ADR 0079): the decoded text, how well the
/// sampled patch correlates with the expected one, and the verdict.
@immutable
final class QrCopyCheck {
  /// Creates a result.
  const factory({
    required String? text,
    required double score,
    required double correlation,
    required double threshold,
  }) = QrCopyCheck._;

  const new _({
    required this.text,
    required this.score,
    required this.correlation,
    required this.threshold,
  });

  /// The decoded text, or null when the code did not read.
  final String? text;

  /// How well the sampled patch follows the expected pattern through a
  /// camera's blur, 0 to 1: near 1 for an original, lower for a copy, 0
  /// for no patch.
  final double score;

  /// The plain correlation of the samples with the expected pattern, -1 to
  /// 1; it falls with camera blur as well as with copying.
  final double correlation;

  /// The score from which a print counts as an original.
  final double threshold;

  /// Original, copy or unreadable.
  QrCopyVerdict get verdict => text == null
      ? QrCopyVerdict.unreadable
      : (score >= threshold ? QrCopyVerdict.original : QrCopyVerdict.copy);
}
