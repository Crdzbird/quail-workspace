/// Where a phone is in a handshake (ADR 0075), and what its code shows.
enum QrHandshakeStep {
  /// Shows the hash of its key; waits for the other phone's code.
  offer,

  /// Has the other phone's offer and shows its own key.
  answer,

  /// Has the other key and shows the digits; its code carries its key and
  /// its encrypted payload.
  confirm,

  /// Has the other phone's payload. Its code stays the confirm code, for
  /// the other phone to finish.
  done,

  /// Stopped; see `QrHandshake.failure`.
  failed,
}
