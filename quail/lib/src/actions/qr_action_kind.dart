/// What a scanned code lets the user do (ADR 0046).
enum QrActionKind {
  /// Open a link or deep link.
  open,

  /// Call a phone number.
  call,

  /// Write a text message.
  message,

  /// Write an email.
  email,

  /// Join a Wi-Fi network.
  joinWifi,

  /// Save a contact card.
  addContact,

  /// Add an event to a calendar.
  addEvent,

  /// Show a place on a map.
  showMap,

  /// Copy text.
  copy,
}
