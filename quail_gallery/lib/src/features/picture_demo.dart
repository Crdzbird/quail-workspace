import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

Widget _picture(String asset, Color ink) => SizedBox.square(
  dimension: 200,
  child: QuailPictureCode(
    data: 'https://pub.dev/packages/quail',
    image: AssetImage(asset),
    foreground: SolidBrush(ink),
  ),
);

/// The gallery's logo and mark drawn into codes as halftones.
Widget pictureDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    _picture('assets/mark.png', const Color(0xFF1B1F24)),
    _picture('assets/logo.png', const Color(0xFF3B0D4C)),
  ],
);
