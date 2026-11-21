import 'package:material_ui/material_ui.dart';
import 'package:quail_extension/src/popup_page_state.dart';

/// The popup: a random look for the page at [url], re-roll, safety, pins
/// and SVG and PNG output (ADR 0027).
final class PopupPage extends StatefulWidget {
  /// Creates the popup for the address [url] returns.
  const factory({required Future<String> Function() url, Key? key}) =
      PopupPage._;

  const new _({required this.url, super.key});

  /// Where the address comes from: the active tab in the extension.
  final Future<String> Function() url;

  @override
  State<PopupPage> createState() => PopupPageState();
}
