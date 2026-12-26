import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/motion/motion_driver.dart';
import 'package:quail_flutter/src/widget/artwork_resolver.dart';
import 'package:quail_flutter/src/widget/code_view.dart';
import 'package:quail_flutter/src/widget/contrast_check.dart';
import 'package:quail_flutter/src/widget/image_resolver.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/scene_memo.dart';

/// State of [QuailCode]: caches the scene, resolves images, runs motion.
final class QuailCodeState extends State<QuailCode>
    with SingleTickerProviderStateMixin {
  /// The scene cache.
  final SceneMemo memo = SceneMemo();

  /// The motion driver.
  late final MotionDriver motion = MotionDriver(this);

  ui.Image? _logo;
  ui.Image? _background;
  double _veil = 0;

  /// The pending image contrast measurement, if any.
  Future<void>? contrast;

  /// The logo's measured artwork (ADR 0031).
  late final ArtworkResolver artwork = ArtworkResolver(_ready);
  late final ImageResolver _logoResolver = ImageResolver((image) {
    setState(() => _logo = image);
    artwork.measure(image, widget.logo);
  });
  late final ImageResolver _backgroundResolver = ImageResolver((image) {
    setState(() => _background = image);
    contrast = applyImageContrast(
      image,
      memo.scene,
      widget,
      isMounted: () => mounted,
      setVeil: (veil) => setState(() => _veil = veil),
    );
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
    artwork.measure(_logo, widget.logo);
    _backgroundResolver.resolve(widget.background.image, config);
  }

  void _ready() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    memo.update(widget, _ready, logo: artwork.specOf(widget.logo));
    final scene = memo.scene;
    motion.sync(
      widget.motion,
      scene,
      widget.brushes,
      reduced: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
      quiet: memo.quiet,
    );
    return scene == null
        ? emptyView(context, widget, memo.error)
        : codeView(
            widget: widget,
            scene: scene,
            motion: motion,
            background: _background,
            logo: _logo,
            veil: _veil,
          );
  }

  @override
  void dispose() {
    _logoResolver.dispose();
    _backgroundResolver.dispose();
    motion.dispose();
    super.dispose();
  }
}
