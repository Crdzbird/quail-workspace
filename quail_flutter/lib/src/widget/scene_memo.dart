import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/scene/scene_builder.dart';
import 'package:quail_flutter/src/scene/scene_key.dart';
import 'package:quail_flutter/src/widget/contrast_check.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// Rebuilds a scene only when the inputs that shape it change (R9).
final class SceneMemo {
  /// Creates an empty memo.
  factory() = SceneMemo._;

  new _();

  String? _key;

  /// The current scene, or null after an encoding error.
  QuailScene? scene;

  /// The last encoding error, if any.
  Object? error;

  /// How many scenes were built; tests use it to check caching.
  int builds = 0;

  /// Updates [scene] for [widget] when its inputs changed.
  void update(QuailCode widget) {
    final logo = widget.logo;
    final key = sceneKey(
      data: widget.data,
      options: widget.encodeOptions,
      style: widget.style,
      logo: logo?.spec,
      autoRaiseEcc: logo?.autoRaiseEcc ?? true,
    );
    if (key == _key) {
      return;
    }
    _key = key;
    builds++;
    try {
      scene = buildScene(
        data: widget.data,
        encodeOptions: widget.encodeOptions,
        style: widget.style,
        logo: logo?.spec,
        autoRaiseEcc: logo?.autoRaiseEcc ?? true,
      );
      error = null;
      reportBrushContrast(widget);
    } on Exception catch (e) {
      scene = null;
      error = e;
    }
  }
}
