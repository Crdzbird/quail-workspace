part of 'qr_content.dart';

String _vcardText(String v) => v
    .replaceAll(r'\', r'\\')
    .replaceAll(',', r'\,')
    .replaceAll(';', r'\;')
    .replaceAll('\n', r'\n');

/// A contact card (vCard per RFC 6350, or MeCard).
final class ContactContent extends QrContent {
  /// Creates a contact named [name].
  const factory(
    String name, {
    List<String> phones,
    List<String> emails,
    String? organization,
    String? url,
    String? address,
    String? note,
    ContactFormat format,
  }) = ContactContent._;

  const new _(
    this.name, {
    this.phones = const [],
    this.emails = const [],
    this.organization,
    this.url,
    this.address,
    this.note,
    this.format = ContactFormat.vcard,
  });

  /// Formatted name.
  final String name;

  /// Phone numbers.
  final List<String> phones;

  /// Email addresses.
  final List<String> emails;

  /// Organization, if any.
  final String? organization;

  /// Web address, if any.
  final String? url;

  /// Postal address, if any.
  final String? address;

  /// Note, if any.
  final String? note;

  /// Payload format to build.
  final ContactFormat format;

  @override
  String toPayload() => format == ContactFormat.mecard ? _mecard() : _vcard();

  String _mecard() {
    String f(String key, String? v) =>
        v == null ? '' : '$key:${escapeField(v)};';
    return 'MECARD:${f('N', name)}${phones.map((p) => f('TEL', p)).join()}'
        '${emails.map((e) => f('EMAIL', e)).join()}${f('ORG', organization)}'
        '${f('URL', url)}${f('ADR', address)}${f('NOTE', note)};';
  }

  String _vcard() {
    String f(String key, String? v) =>
        v == null ? '' : '$key:${_vcardText(v)}\r\n';
    return 'BEGIN:VCARD\r\nVERSION:3.0\r\n${f('FN', name)}'
        '${phones.map((p) => f('TEL', p)).join()}'
        '${emails.map((e) => f('EMAIL', e)).join()}${f('ORG', organization)}'
        '${f('URL', url)}${f('ADR', address)}${f('NOTE', note)}END:VCARD';
  }
}
