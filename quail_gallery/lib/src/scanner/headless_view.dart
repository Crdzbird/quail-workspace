import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/scanner/headless_state.dart';

/// The controller with no scanner widget: state, hints and results as text,
/// for apps that draw everything themselves.
final class HeadlessView extends StatefulWidget {
  /// Creates the view.
  const factory(
    ScannerController controller, {
    required void Function(TrackedCode code) onDetect,
    Key? key,
  }) = HeadlessView._;

  const new _(this.controller, {required this.onDetect, super.key});

  /// The scanner.
  final ScannerController controller;

  /// Called with each confirmed code.
  final void Function(TrackedCode code) onDetect;

  @override
  State<HeadlessView> createState() => HeadlessState();
}
