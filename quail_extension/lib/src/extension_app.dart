import 'package:material_ui/material_ui.dart';
import 'package:quail_extension/src/popup_page.dart';
import 'package:quail_extension/src/tab_url.dart';

/// The extension's popup (ADR 0027), with the bundled Roboto so it loads
/// nothing from the network.
final class ExtensionApp extends StatelessWidget {
  /// Creates the app.
  const factory({Key? key}) = ExtensionApp._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'quail random QR',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Roboto',
      colorSchemeSeed: const Color(0xFF5B2A86),
    ),
    home: const Scaffold(body: PopupPage(url: activeTabUrl)),
  );
}
