/// Flutter widgets that paint quail QR codes.
library;

export 'package:quail/quail.dart';

export 'src/brush/image_brush.dart' show ImageBrush;
export 'src/brush/linear_gradient_brush.dart' show LinearGradientBrush;
export 'src/brush/qr_brush.dart' show QrBrush;
export 'src/brush/radial_gradient_brush.dart' show RadialGradientBrush;
export 'src/brush/shader_brush.dart' show ShaderBrush;
export 'src/brush/solid_brush.dart' show SolidBrush;
export 'src/brush/sweep_gradient_brush.dart' show SweepGradientBrush;
export 'src/contrast/contrast_guard.dart' show brushContrast, contrastRatio;
export 'src/contrast/contrast_report.dart' show QrContrastReport;
export 'src/contrast/image_contrast.dart' show imageContrast;
export 'src/contrast/qr_contrast_guard.dart' show QrContrastGuard;
export 'src/motion/effect_model.dart'
    show
        moduleDelay,
        moduleLook,
        moduleProgress,
        scannableFloor,
        scannableThroughout,
        scannableWhenSettled;
export 'src/motion/qr_effect_easing.dart' show QrEffectEasing;
export 'src/motion/qr_effect_look.dart' show QrEffectLook;
export 'src/motion/qr_effect_order.dart' show QrEffectOrder;
export 'src/motion/qr_module_effect.dart' show QrModuleEffect;
export 'src/motion/quail_motion.dart' show QuailMotion;
export 'src/scene/layer_path.dart' show buildLayerPath;
export 'src/scene/quail_scene.dart' show QuailScene;
export 'src/scene/scene_builder.dart'
    show backgroundBuildBytes, buildScene, buildSceneInBackground;
export 'src/widget/qr_background.dart' show QrBackground;
export 'src/widget/quail_brushes.dart' show QuailBrushes;
export 'src/widget/quail_code.dart' show QuailCode;
export 'src/widget/quail_logo.dart' show QuailLogo;
export 'src/widget/quail_painter.dart' show QuailPainter;
