import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

Widget _brand(String asset) => FutureBuilder<QuailBrand>(
  future: brandFromLogo(AssetImage(asset)),
  builder: (_, s) => switch (s.data) {
    final brand? => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 170,
          child: brand.code('https://pub.dev/packages/quail'),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in brand.palette)
              Container(width: 16, height: 16, color: c),
            Text('  ${brand.shapes}', style: const TextStyle(fontSize: 11)),
          ],
        ),
      ],
    ),
    null => const SizedBox.square(dimension: 170),
  },
);

/// Brands made from the gallery's two logos with one call each.
Widget brandDemo() => Wrap(
  spacing: 24,
  runSpacing: 16,
  children: [_brand('assets/logo.png'), _brand('assets/mark.png')],
);
