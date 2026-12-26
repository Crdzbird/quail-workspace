import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/designer/quail_design.dart';
import 'package:quail_flutter/src/designer/quail_designer_state.dart';

/// A ready-made code designer (ADR 0060): a live preview of [data], the
/// preset shapes and palettes as chips, an icon switch, and a verdict that
/// renders and reads the code after every change. [onChanged] gets each
/// new design.
final class QuailDesigner extends StatefulWidget {
  /// Creates the designer.
  const factory({
    required String data,
    QuailDesign initial,
    ValueChanged<QuailDesign>? onChanged,
    Key? key,
  }) = QuailDesigner._;

  const new _({
    required this.data,
    this.initial = const QuailDesign(),
    this.onChanged,
    super.key,
  });

  /// The payload to preview.
  final String data;

  /// The first design.
  final QuailDesign initial;

  /// Called with each new design.
  final ValueChanged<QuailDesign>? onChanged;

  @override
  State<QuailDesigner> createState() => QuailDesignerState();
}
