import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/spike/spike_page.dart';

/// The quail gallery application.
final class GalleryApp extends StatelessWidget {
  /// Creates the gallery application.
  const factory({Key? key}) = GalleryApp._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'quail gallery', home: SpikePage());
  }
}
