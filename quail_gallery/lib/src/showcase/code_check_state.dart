import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';

const Map<QrScanVerdict, Color> _colors = {
  QrScanVerdict.ok: Color(0xFF2E7D32),
  QrScanVerdict.risky: Color(0xFFEF6C00),
  QrScanVerdict.failing: Color(0xFFC62828),
};

/// State of [CodeCheck]: analyzes on change, verifies on request.
final class CodeCheckState extends State<CodeCheck> {
  QuailScene? _scene;
  QrScannabilityReport? _report;
  String _verified = '';

  /// The last verification, for tests: empty, "reading", "read" or
  /// "not read".
  String get verified => _verified;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _analyze();
  }

  @override
  void didUpdateWidget(CodeCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    _analyze();
  }

  void _analyze() {
    final c = widget.code;
    try {
      final scene = buildScene(
        data: c.data,
        encodeOptions: c.encodeOptions,
        style: c.style,
        logo: c.logo?.spec,
        autoRaiseEcc: c.logo?.autoRaiseEcc ?? true,
      );
      _scene = scene;
      _report = analyzeScene(
        scene,
        size: Size.square(widget.size),
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        brushes: c.brushes,
        background: c.background,
      );
    } on Exception {
      _scene = null;
      _report = null;
    }
    _verified = '';
  }

  Future<void> _verify() async {
    final scene = _scene;
    if (scene == null) {
      return;
    }
    setState(() => _verified = 'reading');
    final result = await verifyScene(
      scene,
      utf8.encode(widget.code.data),
      brushes: widget.code.brushes,
      background: widget.code.background,
    );
    if (mounted) {
      setState(() => _verified = result.matches ? 'read' : 'not read');
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    if (report == null) {
      return const SizedBox.shrink();
    }
    final problems = report.problems.map((r) => r.check.name).join(', ');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${report.verdict.name} ${report.score}',
          style: TextStyle(fontSize: 11, color: _colors[report.verdict]),
        ),
        Tooltip(
          message: problems.isEmpty ? 'no problems found' : problems,
          child: TextButton(onPressed: _verify, child: const Text('Verify')),
        ),
        Text(_verified, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
