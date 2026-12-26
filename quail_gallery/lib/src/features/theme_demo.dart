import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const Map<QrIcon, String> _payloads = {
  QrIcon.link: 'https://example.com',
  QrIcon.wifi: 'WIFI:T:WPA;S:quail;P:hello;;',
  QrIcon.contact: 'MECARD:N:Ada Quail;TEL:+34600000000;;',
  QrIcon.mail: 'mailto:hello@example.com',
  QrIcon.phone: 'tel:+15550100',
  QrIcon.location: 'geo:41.3874,2.1686',
  QrIcon.calendar:
      'BEGIN:VEVENT\nSUMMARY:Launch\nDTSTART:20270115T100000Z\nEND:VEVENT',
  QrIcon.payment: 'bitcoin:bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq',
};

Widget _themed(String name, Color surface) => ColoredBox(
  color: surface,
  child: Padding(
    padding: const EdgeInsets.all(12),
    child: DefaultTextStyle.merge(
      style: TextStyle(
        color: surface.computeLuminance() < 0.3
            ? const Color(0xFFF1F3F5)
            : const Color(0xFF1B1F24),
      ),
      child: QuailTheme(
        data: QuailThemeData.fromColors(
          primary: const Color(0xFF3D7BFD),
          surface: surface,
        ),
        child: labelledCode(name, const QuailCode(data: 'https://example.com')),
      ),
    ),
  ),
);

/// Codes in an app's colours on light and dark surfaces, and the drawn
/// icon each kind of payload gets.
Widget themeDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    _themed('light theme', const Color(0xFFF7F9FC)),
    _themed('dark theme', const Color(0xFF121418)),
    for (final MapEntry(:key, :value) in _payloads.entries)
      labelledCode(
        key.name,
        QuailCode(data: value, logo: QuailLogo.forContent(value)),
      ),
  ],
);
