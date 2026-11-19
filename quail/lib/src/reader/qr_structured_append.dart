/// Position of a symbol in a structured-append sequence (merging arrives
/// in phase 2, ADR 0013).
final class QrStructuredAppend {
  /// Creates sequence info.
  const factory({required int index, required int count, required String id}) =
      QrStructuredAppend._;

  const new _({required this.index, required this.count, required this.id});

  /// Zero-based position in the sequence.
  final int index;

  /// Number of symbols in the sequence.
  final int count;

  /// Identifier shared by the sequence.
  final String id;
}
