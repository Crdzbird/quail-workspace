import 'dart:typed_data';
import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/motion/data_field.dart';
import 'package:quail_flutter/src/motion/field_paint.dart';
import 'package:quail_flutter/src/motion/layer_fade.dart';
import 'package:quail_flutter/src/motion/module_field.dart';
import 'package:quail_flutter/src/motion/qr_module_effect.dart';
import 'package:quail_flutter/src/motion/sdf_shape.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';

/// A transition from one scene (or nothing) to another (ADR 0016). It
/// owns its field images; call [dispose] when it ends.
final class SceneTransition {
  /// Creates a transition; see `buildTransition`.
  factory({
    required QuailScene? from,
    required QuailScene to,
    required QrModuleEffect effect,
    required Map<LayerRole, LayerFade> fades,
    required DataField data,
    required ({Uint8List? from, Uint8List to}) states,
    required (SdfShape?, SdfShape?) shapes,
  }) = SceneTransition._;

  new _({
    required this.from,
    required this.to,
    required this.effect,
    required this.fades,
    required this.data,
    required this.states,
    required this.shapes,
  });

  /// The old scene, or null for a reveal.
  final QuailScene? from;

  /// The new scene.
  final QuailScene to;

  /// How modules move.
  final QrModuleEffect effect;

  /// Cross-fades per layer; the data entry is used until the shader loads.
  final Map<LayerRole, LayerFade> fades;

  /// The data layer's fields.
  final DataField data;

  /// Field states of the old and new scenes.
  final ({Uint8List? from, Uint8List to}) states;

  /// Old and new module shapes in shape mode.
  final (SdfShape?, SdfShape?) shapes;

  final List<Image> _images = [];

  /// Creates the field images and shaders once [program] is loaded.
  void prepare(FragmentProgram? program) {
    if (program == null || data.toField != null) {
      return;
    }
    final blend = data.shapeMode ? BlendMode.srcOver : BlendMode.dstIn;
    final (a, b) = shapes;
    FieldPaint field(QuailScene scene, Uint8List rgba, {required bool enter}) {
      final image = fieldImage(rgba, scene.code.size);
      _images.add(image);
      return FieldPaint(
        program: program,
        state: image,
        cells: scene.code.size,
        origin: scene.gridOrigin,
        effect: effect,
        entering: enter,
        blendMode: blend,
        shapeA: data.shapeMode ? a : null,
        shapeB: data.shapeMode && a != b ? b : null,
      );
    }

    final old = from;
    final oldStates = states.from;
    data
      ..toField = field(to, states.to, enter: true)
      ..fromField = old == null || oldStates == null
          ? null
          : field(old, oldStates, enter: false);
  }

  /// Releases the field images.
  void dispose() {
    for (final image in _images) {
      image.dispose();
    }
    _images.clear();
  }
}
