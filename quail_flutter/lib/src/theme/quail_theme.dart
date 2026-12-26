import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/theme/quail_theme_data.dart';

/// Gives every `QuailCode` below it [data]'s colours, unless the code sets
/// brushes or a background of its own (ADR 0040).
final class QuailTheme extends InheritedWidget {
  /// Creates the theme.
  const factory({
    required QuailThemeData data,
    required Widget child,
    Key? key,
  }) = QuailTheme._;

  const new _({required this.data, required super.child, super.key});

  /// The colours.
  final QuailThemeData data;

  /// The nearest theme's data, or null without one.
  static QuailThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<QuailTheme>()?.data;

  @override
  bool updateShouldNotify(QuailTheme oldWidget) => oldWidget.data != data;
}
