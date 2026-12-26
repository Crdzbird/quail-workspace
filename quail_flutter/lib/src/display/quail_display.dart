import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/display/display_brightness.dart';
import 'package:quail_flutter/src/display/quail_display_state.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// A code shown on a screen to be scanned (ADR 0035): as large as the
/// screen allows with a light margin around it, on a light surface whatever
/// the app's theme, and the screen turned up while it is visible.
final class QuailDisplay extends StatefulWidget {
  /// Creates a display of [code].
  const factory({
    required QuailCode code,
    String? title,
    String? caption,
    DisplayBrightness? brightness,
    Color surface,
    Key? key,
  }) = QuailDisplay._;

  const new _({
    required this.code,
    this.title,
    this.caption,
    this.brightness,
    this.surface = const Color(0xFFFFFFFF),
    super.key,
  });

  /// The code.
  final QuailCode code;

  /// A line above the code, such as the network or ticket name.
  final String? title;

  /// A line below the code, such as what scanning does.
  final String? caption;

  /// Raises the screen while shown, if given.
  final DisplayBrightness? brightness;

  /// The light surface behind the code.
  final Color surface;

  @override
  State<QuailDisplay> createState() => QuailDisplayState();
}
