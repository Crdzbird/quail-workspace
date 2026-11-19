part of 'qr_content.dart';

/// A location (`geo:`, RFC 5870).
final class GeoContent extends QrContent {
  /// Creates a location.
  const factory(
    double latitude,
    double longitude, {
    double? altitude,
    String? query,
  }) = GeoContent._;

  const new _(this.latitude, this.longitude, {this.altitude, this.query});

  /// Latitude in degrees, -90 to 90.
  final double latitude;

  /// Longitude in degrees, -180 to 180.
  final double longitude;

  /// Altitude in metres, if any.
  final double? altitude;

  /// A search query (common `?q=` extension), if any.
  final String? query;

  @override
  String toPayload() {
    final alt = altitude == null ? '' : ',$altitude';
    return 'geo:$latitude,$longitude$alt${_query({'q': query})}';
  }
}
