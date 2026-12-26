import 'package:quail/src/compress/dictionaries.dart';

/// The built-in dictionaries of compressed payloads (ADR 0068). The index
/// of each is stored in the payload, so the order never changes.
enum QrDictionary {
  /// Web links.
  url(urlDictionary),

  /// JSON documents.
  json(jsonDictionary),

  /// vCard and MeCard contacts.
  contact(contactDictionary),

  /// Wi-Fi joining codes.
  wifi(wifiDictionary),

  /// Plain text.
  text(textDictionary);

  new(this.phrases);

  /// The dictionary's text: phrases the data may repeat, and whose bytes
  /// prime the literal probabilities.
  final String phrases;
}
