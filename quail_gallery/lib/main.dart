import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/app/gallery_app.dart';
import 'package:quail_web/quail_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QuailWeb.ensureInitialized();
  runApp(const GalleryApp());
}
