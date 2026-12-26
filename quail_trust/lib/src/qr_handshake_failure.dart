/// Why a handshake stopped (ADR 0075).
enum QrHandshakeFailure {
  /// The key shown does not match the hash in the offer scanned before:
  /// another phone, or someone in the middle.
  keyMismatch,

  /// The phone's own key came back, as from a mirror or a relay.
  reflected,

  /// The other phone's key changed after it was accepted, or its payload
  /// does not authenticate.
  tampered,
}
