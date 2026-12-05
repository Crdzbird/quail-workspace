import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/lab/lab_code.dart';
import 'package:quail_gallery/src/lab/lab_colours.dart';
import 'package:quail_gallery/src/lab/lab_inputs.dart';
import 'package:quail_gallery/src/lab/lab_model.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';

String _name(Enum? v) => v?.name ?? 'none (module shapes)';

/// Every control of the pattern lab, each writing to [m].
List<Widget> labControls(LabModel m) => [
  labMenu<QrPatternStyle?>(
    'pattern',
    [null, ...QrPatternStyle.values],
    m.style,
    _name,
    (v) => m.update((m) => m.style = v),
  ),
  labSlider('pitch', m.pitch, 0.25, 1, 15, (v) {
    m.update((m) => m.pitch = v);
  }),
  labSlider('light', m.light, 0, 1.2, 24, (v) {
    m.update((m) => m.light = v);
  }),
  labSlider('dark', m.dark, 0, 1.2, 24, (v) {
    m.update((m) => m.dark = v);
  }),
  labSwitch('patterned finders', m.patternedFinders, (v) {
    m.update((m) => m.patternedFinders = v);
  }),
  labMenu<String>(
    'outline',
    labOutlines.keys.toList(),
    m.outline,
    (v) => v,
    (v) => m.update((m) => m.outline = v),
  ),
  labMenu<SilhouetteFit>(
    'fit',
    SilhouetteFit.values,
    m.fit,
    _name,
    (v) => m.update((m) => m.fit = v),
  ),
  labMenu<EyeShape>(
    'finder frame',
    frameShapes,
    m.frame,
    _name,
    (v) => m.update((m) => m.frame = v),
  ),
  labSlider('frame radius', m.frameRadius, 0, 3.5, 7, (v) {
    m.update((m) => m.frameRadius = v);
  }),
  labMenu<EyeShape>(
    'finder ball',
    ballShapes,
    m.ball,
    _name,
    (v) => m.update((m) => m.ball = v),
  ),
  labMenu<DecorationPattern>(
    'decoration',
    DecorationPattern.values,
    m.decoration,
    _name,
    (v) => m.update((m) => m.decoration = v),
  ),
  labSlider('ring band', m.ringBand.toDouble(), 0, 12, 12, (v) {
    m.update((m) => m.ringBand = v.round());
  }),
  labMenu<LabColours>(
    'colours',
    LabColours.values,
    m.colours,
    _name,
    (v) => m.update((m) => m.colours = v),
  ),
  labSwitch('logo', m.logo, (v) => m.update((m) => m.logo = v)),
];
