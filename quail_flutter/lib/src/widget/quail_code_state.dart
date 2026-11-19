import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/motion/motion_driver.dart';
import 'package:quail_flutter/src/widget/code_view.dart';
import 'package:quail_flutter/src/widget/contrast_check.dart';
import 'package:quail_flutter/src/widget/image_resolver.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/scene_memo.dart';

/// State of [QuailCode]: caches the scene, resolves images and runs the
/// motion.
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

  late final ImageResolver _logoResolver = ImageResolver(
    (image) => setState(() => _logo = image),
  );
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
    _backgroundResolver.resolve(widget.background.image, config);
  }

  void _ready() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    memo.update(widget, _ready);
    final scene = memo.scene;
    motion.sync(
      widget.motion,
      scene,
      widget.brushes,
      reduced: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
    );
    final error = memo.error;
    if (scene == null) {
      return (error == null
              ? null
              : widget.errorBuilder?.call(context, error)) ??
          const SizedBox.shrink();
    }
    return codeView(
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
