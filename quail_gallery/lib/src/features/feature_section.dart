import 'package:material_ui/material_ui.dart';

/// One feature of the roadmap on the Features tab: its number and name, a
/// sentence about it and its demo.
Widget featureSection(int number, String name, String about, Widget demo) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$number. $name',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(about),
            const SizedBox(height: 12),
            demo,
          ],
        ),
      ),
    );
