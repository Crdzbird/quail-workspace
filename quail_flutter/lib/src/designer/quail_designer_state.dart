import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/designer/design_verdict.dart';
import 'package:quail_flutter/src/designer/designer_choice.dart';
import 'package:quail_flutter/src/designer/quail_design.dart';
import 'package:quail_flutter/src/designer/quail_designer.dart';
import 'package:quail_flutter/src/presets/qr_presets.dart';

String _say(DesignVerdict? v) => switch (v) {
  null => 'Checking...',
  (reads: true, inside: true, :final contrast) =>
    'Scans: read back, contrast ${contrast.toStringAsFixed(1)}:1',
  (reads: true, :final contrast, inside: false) =>
    'Scans here, but outside the safe envelope '
        '(contrast ${contrast.toStringAsFixed(1)}:1)',
  (reads: false, contrast: _, inside: _) => 'Does not scan',
};

/// State of [QuailDesigner].
final class QuailDesignerState extends State<QuailDesigner> {
  late QuailDesign _design = widget.initial;
  late Future<DesignVerdict> _verdict = designVerdict(_design, widget.data);

  void _set(QuailDesign d) {
    setState(() {
      _design = d;
      _verdict = designVerdict(d, widget.data);
    });
    widget.onChanged?.call(d);
  }

  Widget _row(List<Widget> chips) =>
      Wrap(spacing: 8, runSpacing: 8, children: chips);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(dimension: 220, child: _design.code(widget.data)),
      FutureBuilder<DesignVerdict>(
        future: _verdict,
        builder: (_, s) =>
            Semantics(liveRegion: true, child: Text(_say(s.data))),
      ),
      const SizedBox(height: 12),
      _row([
        for (final s in QrPresets.styles)
          DesignerChoice(
            label: s,
            selected: s == _design.shapes,
            onTap: () => _set(_design.copyWith(shapes: s)),
          ),
      ]),
      const SizedBox(height: 8),
      _row([
        for (final p in QrPresets.palettes)
          DesignerChoice(
            label: p,
            swatch: QrPresets.named('classic $p')
                .brushes
                .foreground
                .colors
                .first,
            selected: p == _design.palette,
            onTap: () => _set(_design.copyWith(palette: p)),
          ),
        DesignerChoice(
          label: 'icon',
          selected: _design.icon,
          onTap: () => _set(_design.copyWith(icon: !_design.icon)),
        ),
      ]),
    ],
  );
}
