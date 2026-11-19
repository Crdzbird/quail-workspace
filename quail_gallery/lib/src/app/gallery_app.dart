import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/home/gallery_home.dart';

/// The quail gallery application.
final class GalleryApp extends StatelessWidget {
  /// Creates the gallery application.
  const factory({Key? key}) = GalleryApp._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'quail gallery',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF3949AB)),
      home: const GalleryHome(),
    );
  }
}
