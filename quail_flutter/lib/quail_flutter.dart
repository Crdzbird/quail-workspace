/// Flutter widgets that paint and scan quail QR codes.
library;

export 'package:quail/quail.dart';

export 'src/analysis/analyze_scene.dart' show analyzeScene;
export 'src/analysis/verify_scene.dart' show verifyScene;
export 'src/anchor/anchor_matrix.dart' show anchorMatrix;
export 'src/anchor/anchor_smoother.dart' show AnchorSmoother;
export 'src/anchor/quail_anchor.dart' show QuailAnchor;
export 'src/batch/scan_batch.dart' show ScanBatch;
export 'src/brand/brand_from_logo.dart' show brandFromLogo;
export 'src/brand/quail_brand.dart' show QuailBrand;
export 'src/brush/image_brush.dart' show ImageBrush;
export 'src/brush/linear_gradient_brush.dart' show LinearGradientBrush;
export 'src/brush/palette_brush.dart' show PaletteBrush;
export 'src/brush/qr_brush.dart' show QrBrush;
export 'src/brush/radial_gradient_brush.dart' show RadialGradientBrush;
export 'src/brush/shader_brush.dart' show ShaderBrush;
export 'src/brush/solid_brush.dart' show SolidBrush;
export 'src/brush/sweep_gradient_brush.dart' show SweepGradientBrush;
export 'src/contrast/color_vision_contrast.dart' show colorVisionContrast;
export 'src/contrast/contrast_guard.dart' show brushContrast, contrastRatio;
export 'src/contrast/contrast_report.dart' show QrContrastReport;
export 'src/contrast/fix_brush_contrast.dart' show fixBrushContrast;
export 'src/contrast/fix_contrast.dart' show fixContrast;
export 'src/contrast/image_contrast.dart' show imageContrast;
export 'src/contrast/qr_color_vision.dart' show QrColorVision;
export 'src/contrast/qr_contrast_guard.dart' show QrContrastGuard;
export 'src/contrast/simulate_color_vision.dart' show simulateColorVision;
export 'src/designer/design_verdict.dart' show DesignVerdict, designVerdict;
export 'src/designer/quail_design.dart' show QuailDesign;
export 'src/designer/quail_designer.dart' show QuailDesigner;
export 'src/diff/quail_code_diff.dart' show QuailCodeDiff;
export 'src/display/code_png.dart' show codePng;
export 'src/display/display_brightness.dart' show DisplayBrightness;
export 'src/display/quail_display.dart' show QuailDisplay;
export 'src/export/code_pdf.dart' show codePdf;
export 'src/export/code_svg.dart' show codeSvg;
export 'src/fingerprint/fingerprint_art.dart' show fingerprintArt;
export 'src/fingerprint/fingerprint_hash.dart' show fingerprintHash;
export 'src/fingerprint/quail_fingerprint.dart' show QuailFingerprint;
export 'src/glyph/glyph_from_path.dart' show glyphFromPath;
export 'src/glyph/quail_glyph_code.dart' show QuailGlyphCode;
export 'src/glyph/quail_symbol.dart' show QuailSymbol;
export 'src/icons/icon_image.dart' show IconImage;
export 'src/icons/qr_icon.dart' show QrIcon;
export 'src/label/text_image.dart' show TextImage;
export 'src/layers/quail_color_layers.dart' show QuailColorLayers;
export 'src/micro/quail_micro_code.dart' show QuailMicroCode;
export 'src/motion/qr_effect_easing.dart' show QrEffectEasing;
export 'src/motion/qr_effect_look.dart' show QrEffectLook;
export 'src/motion/qr_effect_order.dart' show QrEffectOrder;
export 'src/motion/qr_effect_scannability.dart' show QrEffectScannability;
export 'src/motion/qr_module_effect.dart' show QrModuleEffect;
export 'src/motion/quail_motion.dart' show QuailMotion;
export 'src/motion_export/code_gif.dart' show codeGif;
export 'src/motion_export/qr_motion_gif.dart' show QrMotionGif;
export 'src/nested/quail_nested_code.dart' show QuailNestedCode;
export 'src/picture/quail_picture_code.dart' show QuailPictureCode;
export 'src/presets/qr_preset.dart' show QrPreset;
export 'src/presets/qr_presets.dart' show QrPresets;
export 'src/random/quail_random_text.dart' show QuailRandomText;
export 'src/random/random_look_paint.dart' show QrRandomLookPaint;
export 'src/rotating/quail_rotating_code.dart' show QuailRotatingCode;
export 'src/scanner/control_button.dart' show ControlButton;
export 'src/scanner/control_glyph.dart' show ControlGlyph;
export 'src/scanner/flutter_image_decoder.dart' show decodeImageBytes;
export 'src/scanner/overlay/code_outline.dart' show CodeOutline;
export 'src/scanner/overlay/corner_brackets.dart' show CornerBrackets;
export 'src/scanner/overlay/dim_outside.dart' show DimOutside;
export 'src/scanner/overlay/overlay_frame.dart' show OverlayFrame;
export 'src/scanner/overlay/pulse.dart' show Pulse;
export 'src/scanner/overlay/scan_line.dart' show ScanLine;
export 'src/scanner/overlay/scanner_overlay.dart' show ScannerOverlay;
export 'src/scanner/overlay/success_morph.dart' show SuccessMorph;
export 'src/scanner/preview_geometry.dart' show PreviewGeometry;
export 'src/scanner/preview_source.dart' show PreviewSource;
export 'src/scanner/quail_scanner.dart' show QuailScanner;
export 'src/scanner/scan_image.dart' show scanImage;
export 'src/scanner/scan_placement.dart' show ScanPlacement;
export 'src/scanner/scan_window.dart' show ScanWindow;
export 'src/scanner/scanner_capabilities.dart' show ScannerCapabilities;
export 'src/scanner/scanner_controller.dart' show ScannerController;
export 'src/scanner/scanner_controls.dart' show ScannerControls;
export 'src/scanner/scanner_failure.dart'
    show
        CameraMissing,
        CameraPermissionDenied,
        CameraRestricted,
        ScannerFailure,
        SourceFailed;
export 'src/scanner/scanner_feedback.dart' show ScannerFeedback;
export 'src/scanner/scanner_message.dart' show ScannerMessage;
export 'src/scanner/scanner_state.dart'
    show
        ScannerFailed,
        ScannerIdle,
        ScannerPaused,
        ScannerRunning,
        ScannerStarting,
        ScannerState;
export 'src/scanner/strings/scan_hint_strings.dart' show ScanHintStrings;
export 'src/scanner/strings/scanner_strings.dart' show ScannerStrings;
export 'src/scanner/window_shape.dart' show WindowShape;
export 'src/scene/quail_scene.dart' show QuailScene;
export 'src/scene/scene_builder.dart' show buildScene, buildSceneInBackground;
export 'src/screen/quail_screen_code.dart' show QuailScreenCode;
export 'src/shape/silhouette_from_path.dart' show silhouetteFromPath;
export 'src/sticker/sticker_guard.dart' show StickerGuard;
export 'src/stream/quail_data_stream.dart' show QuailDataStream;
export 'src/theme/quail_theme.dart' show QuailTheme;
export 'src/theme/quail_theme_data.dart' show QuailThemeData;
export 'src/watermark/quail_watermark_code.dart' show QuailWatermarkCode;
export 'src/widget/quail_background.dart' show QuailBackground;
export 'src/widget/quail_brushes.dart' show QuailBrushes;
export 'src/widget/quail_code.dart' show QuailCode;
export 'src/widget/quail_logo.dart' show QuailLogo;
export 'src/widget/quail_painter.dart' show QuailPainter;
export 'src/xray/quail_xray.dart' show QuailXray;
