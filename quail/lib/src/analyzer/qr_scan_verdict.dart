/// The analyzer's overall judgement (ADR 0022).
enum QrScanVerdict {
  /// Every check is inside its warning threshold.
  ok,

  /// A check is between its warning and failure thresholds.
  risky,

  /// A check is at or past its failure threshold.
  failing,
}
