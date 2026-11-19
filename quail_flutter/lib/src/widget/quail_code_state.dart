import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/widget/code_view.dart';
import 'package:quail_flutter/src/widget/contrast_check.dart';
import 'package:quail_flutter/src/widget/image_resolver.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/scene_memo.dart';

/// State of [QuailCode]: caches the scene and resolves images.
final class QuailCodeState extends State<QuailCode> {
  /// The scene cache.
  final SceneMemo memo = SceneMemo();
  ui.Image? _logo;
  ui.Image? _background;
  double _veil = 0;

  /// The pending image contrast measurement, if any.
  Future<void>? contrast;

  late final ImageResolver _logoResolver = ImageResolver(
    (image) => setState(() => _logo = image),
  );
  late final ImageResolver _backgroundResolver = ImageResolver((image) {
    setState(() => _background = image);
    contrast = _checkImage(image);
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(QuailCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolve();
  }

  void _resolve() {
    final config = createLocalImageConfiguration(context);
    _logoResolver.resolve(widget.logo?.image, config);
    _backgroundResolver.resolve(widget.background.image, config);
  }

  Future<void> _checkImage(ui.Image image) async {
    final scene = memo.scene;
    final report = scene == null
        ? null
        : await measureImageContrast(image, scene, widget);
    if (!mounted || report == null) {
      return;
    }
    setState(() => _veil = widget.adjustContrast ? report.veil : 0);
    widget.onContrastReport?.call(report);
  }

  @override
  Widget build(BuildContext context) {
    memo.update(widget);
    final scene = memo.scene;
    if (scene == null) {
      return widget.errorBuilder?.call(context, memo.error!) ??
          const SizedBox.shrink();
    }
    return codeView(
      widget: widget,
      scene: scene,
      background: _background,
      logo: _logo,
      veil: _veil,
    );
  }

  @override
  void dispose() {
    _logoResolver.dispose();
    _backgroundResolver.dispose();
    super.dispose();
  }
}
