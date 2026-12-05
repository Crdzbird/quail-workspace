import 'package:material_ui/material_ui.dart';

/// A titled group of codes with a one-line note, for the long showcase
/// pages.
Widget gallerySection(String title, String note, List<Widget> codes) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 2),
        Text(note, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 12),
        Wrap(spacing: 16, runSpacing: 16, children: codes),
      ],
    ),
  );
}

/// A scrolling page of [sections].
Widget sectionedPage(List<Widget> sections) {
  return SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    ),
  );
}
