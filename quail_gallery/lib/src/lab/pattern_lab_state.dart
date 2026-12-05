import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/lab/lab_code.dart';
import 'package:quail_gallery/src/lab/lab_controls.dart';
import 'package:quail_gallery/src/lab/lab_model.dart';
import 'package:quail_gallery/src/lab/lab_snippet.dart';
import 'package:quail_gallery/src/lab/pattern_lab.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';

const _data = 'https://example.com/lab';

/// State of [PatternLab]: owns the settings and redraws on each change.
final class PatternLabState extends State<PatternLab> {
  final LabModel _model = LabModel();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _model,
    builder: (context, _) {
      final code = labCode(_model, _data);
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 24,
          runSpacing: 16,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 320, height: 320, child: code),
                CodeCheck(code: code, size: 320),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: labControls(_model),
            ),
            SizedBox(
              width: 520,
              child: SelectableText(
                labSnippet(_model, _data),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
      );
    },
  );
}
