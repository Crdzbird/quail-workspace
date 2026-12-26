import 'package:meta/meta.dart';

/// A structured address on a Swiss QR-bill (type `S`, ADR 0049).
@immutable
final class SwissAddress {
  /// Creates an address of [name] in [town], [country] (two letters).
  const factory(
    String name, {
    required String postalCode,
    required String town,
    required String country,
    String? street,
    String? building,
  }) = SwissAddress._;

  const new _(
    this.name, {
    required this.postalCode,
    required this.town,
    required this.country,
    this.street,
    this.building,
  });

  /// Name or company.
  final String name;

  /// Street.
  final String? street;

  /// Building number.
  final String? building;

  /// Postal code.
  final String postalCode;

  /// Town.
  final String town;

  /// ISO 3166 country, such as `CH`.
  final String country;

  /// The seven bill lines of this address.
  List<String> lines() => [
    'S',
    name,
    street ?? '',
    building ?? '',
    postalCode,
    town,
    country,
  ];

  /// The address in seven bill lines, or null when they are empty. Combined
  /// addresses (type `K`) keep their two lines as street and town.
  static SwissAddress? fromLines(List<String> l) {
    if (l.every((s) => s.isEmpty)) {
      return null;
    }
    final combined = l[0] == 'K';
    return SwissAddress(
      l[1],
      street: l[2].isEmpty ? null : l[2],
      building: combined || l[3].isEmpty ? null : l[3],
      postalCode: combined ? '' : l[4],
      town: combined ? l[3] : l[5],
      country: l[6],
    );
  }
}
