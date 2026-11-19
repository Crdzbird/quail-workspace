import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

/// Reads `geo:lat,lon[,alt][;params][?q=query]` (RFC 5870).
final class GeoParser implements ContentParser {
  /// Creates the parser.
  const factory() = GeoParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = afterPrefix(text.trim(), 'geo:');
    if (body == null) {
      return null;
    }
    final query = body.indexOf('?');
    final path = (query < 0 ? body : body.substring(0, query)).split(';').first;
    final coords = path.split(',').map(double.tryParse).toList();
    final lat = coords.elementAtOrNull(0);
    final lon = coords.elementAtOrNull(1);
    final alt = coords.elementAtOrNull(2);
    final valid =
        lat != null &&
        lon != null &&
        lat.abs() <= 90 &&
        lon.abs() <= 180 &&
        coords.length <= 3 &&
        (coords.length < 3 || alt != null);
    if (!valid) {
      return MalformedContent('geo', MalformedReason.invalidField, text);
    }
    final params = query < 0
        ? const <String, String>{}
        : Uri.splitQueryString(body.substring(query + 1));
    return GeoContent(lat, lon, altitude: alt, query: params['q']);
  }
}
