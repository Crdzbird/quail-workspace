part of 'scanner_failure.dart';

/// The user refused camera access; [canAsk] is false when the system
/// will not show the prompt again and only Settings can change it.
final class PermissionDenied extends ScannerFailure {
  /// Creates the failure.
  const factory({bool canAsk}) = PermissionDenied._;

  const new _({this.canAsk = true});

  /// Whether asking again can show the system prompt.
  final bool canAsk;
}
