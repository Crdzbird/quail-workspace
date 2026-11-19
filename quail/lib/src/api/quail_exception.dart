/// Thrown when the native core rejects a request.
final class QuailException implements Exception {
  /// Creates an exception for [operation] with the core's [status] code.
  const factory(String operation, int status, String message) =
      QuailException._;

  const new _(this.operation, this.status, this.message);

  /// The operation that failed, for example `geometry`.
  final String operation;

  /// The C ABI status code.
  final int status;

  /// The core's description of [status].
  final String message;

  @override
  String toString() => 'QuailException($operation: $message, status $status)';
}
