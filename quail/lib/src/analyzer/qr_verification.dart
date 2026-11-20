import 'package:quail/src/reader/qr_read_result.dart';

/// What the round-trip verifier found (R6, ADR 0022).
final class QrVerification {
  /// Creates a verification.
  const factory({
    required bool matches,
    required Duration elapsed,
    QrReadResult? result,
    bool supported,
  }) = QrVerification._;

  const new _({
    required this.matches,
    required this.elapsed,
    this.result,
    this.supported = true,
  });

  /// Whether the reader read back exactly the expected payload.
  final bool matches;

  /// Time spent rendering and decoding.
  final Duration elapsed;

  /// The decoded symbol, or null when nothing was read.
  final QrReadResult? result;

  /// False when the native library was built without the reader.
  final bool supported;

  /// Whether anything was decoded, matching or not.
  bool get read => result != null;
}
