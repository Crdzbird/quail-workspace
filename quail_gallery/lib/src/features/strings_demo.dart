import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

Widget _tile(String language) => SizedBox(
  width: 260,
  height: 190,
  child: ColoredBox(
    color: const Color(0xFF1B1F24),
    child: Localizations(
      locale: Locale(language),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: ScannerMessage(
        const ScannerFailed(CameraPermissionDenied()),
        onRetry: () {},
      ),
    ),
  ),
);

/// The scanner's permission message in three of its languages.
Widget stringsDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    for (final l in ['es', 'fr', 'de']) _tile(l),
  ],
);
