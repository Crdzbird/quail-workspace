import 'dart:convert';
import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/analysis/envelope_debug.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/scene/scene_build.dart';
import 'package:quail_flutter/src/scene/scene_builder.dart';
import 'package:quail_flutter/src/widget/memo_key.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// Rebuilds a scene only when the inputs that shape it change (R9).
final class SceneMemo {
  /// Creates an empty memo.
  factory() = SceneMemo._;

  new _();

  String? _key;
  String? _base;
  QrLogo? _logo;

  /// The scene, or null after an error or before a first background build.
  QuailScene? scene;

  /// The last encoding error, if any.
  Object? error;

  /// How many scenes were started; tests use it to check caching.
  int builds = 0;

  /// The latest background build, if any.
  Future<void>? pending;

  /// How many background builds are running.
  int building = 0;

  /// Whether the last rebuild only changed the logo's measured artwork, so
  /// it needs no transition (ADR 0031).
  bool quiet = false;

  /// Rebuilds for changed inputs with [logo] (the widget's spec with any
  /// measured artwork); a background build calls [onReady].
  void update(QuailCode widget, VoidCallback onReady, {QrLogo? logo}) {
    final (:key, :base) = memoKeys(widget, logo);
    if (key == _key) {
      return;
    }
    quiet = base == _base;
    _key = key;
    _base = base;
    _logo = logo;
    builds++;
    if (widget.buildInBackground &&
        utf8.encode(widget.data).length >= backgroundBuildBytes) {
      pending = _later(widget, key, onReady);
      return;
    }
    try {
      _set(key, widget, _run(widget, buildScene));
    } on Exception catch (e) {
      _set(key, widget, null, e);
    }
  }

  Future<void> _later(QuailCode w, String key, VoidCallback onReady) async {
    building++;
    try {
      _set(key, w, await _run(w, buildSceneInBackground));
    } on Object catch (e) {
      _set(key, w, null, e);
    }
    building--;
    onReady();
  }

  T _run<T>(QuailCode w, SceneBuild<T> build) => build(
    data: w.data,
    encodeOptions: w.encodeOptions,
    style: w.style,
    logo: _logo,
    autoRaiseEcc: w.logo?.autoRaiseEcc ?? true,
  );

  void _set(String key, QuailCode widget, QuailScene? built, [Object? e]) {
    if (key != _key) {
      return;
    }
    scene = built;
    error = e;
    if (built != null) {
      reportScene(built, widget);
    }
  }
}
