import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/analysis/scene_contrast.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/contrast_check.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

const Set<QrEnvelopeViolation> _drawn = {
  QrEnvelopeViolation.logo,
  QrEnvelopeViolation.contrast,
  QrEnvelopeViolation.inverted,
  QrEnvelopeViolation.unmeasuredBrush,
};

/// In debug builds, reports what [widget] adds to [scene]'s style outside
/// the safe envelope: its logo, colours and brushes. `QrRenderer` reports
/// the style itself. Image backgrounds are left to the contrast guard.
void debugCheckEnvelope(QuailScene scene, QuailCode widget) {
  assert(() {
    final image = widget.background.image != null;
    final c = sceneContrast(widget.brushes, widget.background);
    final envelope = QrSafeEnvelope(
      code: scene.code,
      logo: widget.logo?.spec,
      contrast: image ? null : c.ratio,
      inverted: c.inverted,
      unmeasuredBrush: !image && c.unmeasured,
    );
    final List<QrEnvelopeViolation> violations;
    try {
      violations = envelope.check(scene.style).where(_drawn.contains).toList();
    } on QuailException {
      return true;
    }
    final key = Object.hash(
      widget.brushes,
      widget.background,
      widget.logo?.spec,
    );
    return debugReportEnvelope(key, 'QuailCode', violations);
  }(), 'reports drawing outside the safe envelope');
}

/// Runs the checks that follow a new scene of [widget]: the brush contrast
/// report and, in debug builds, the envelope check.
void reportScene(QuailScene scene, QuailCode widget) {
  reportBrushContrast(widget);
  debugCheckEnvelope(scene, widget);
}
