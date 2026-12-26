import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/scratch_button.dart';

/// State of [ScratchButton].
final class ScratchButtonState extends State<ScratchButton> {
  String? _result;

  void _run() {
    final r = scratchTest(
      widget.code,
      widget.text,
      trials: 5,
      spareFinders: true,
    );
    setState(
      () => _result =
          'survives ${(r.mean * 100).toStringAsFixed(1)}% of modules covered',
    );
  }

  @override
  Widget build(BuildContext context) => switch (_result) {
    final r? => Text(r),
    null => TextButton(onPressed: _run, child: const Text('Scratch test')),
  };
}
