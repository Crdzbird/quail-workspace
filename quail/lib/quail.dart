/// QR code generation and reading on a deterministic C++20 core: encoding,
/// styled vector geometry, SVG and PDF export, rasterizing, and a headless
/// reader with configurable pipelines and cross-frame tracking.
library;

export 'reader.dart';
export 'src/actions/qr_action.dart' show QrAction;
export 'src/actions/qr_action_kind.dart' show QrActionKind;
export 'src/actions/qr_actions.dart' show actionsFor;
export 'src/actions/qr_link_check.dart' show QrLinkCheck;
export 'src/actions/qr_link_risk.dart' show QrLinkRisk;
export 'src/analyzer/envelope_warning.dart' show QrEnvelopeWarning;
export 'src/analyzer/qr_analyzer.dart' show QrAnalyzer;
export 'src/analyzer/qr_camera.dart' show QrCamera;
export 'src/analyzer/qr_envelope_violation.dart' show QrEnvelopeViolation;
export 'src/analyzer/qr_print_check.dart' show QrPrintCheck;
export 'src/analyzer/qr_safe_envelope.dart' show QrSafeEnvelope;
export 'src/analyzer/qr_scan_check.dart' show QrScanCheck;
export 'src/analyzer/qr_scan_flag.dart' show QrScanFlag;
export 'src/analyzer/qr_scan_reason.dart' show QrScanReason;
export 'src/analyzer/qr_scan_verdict.dart' show QrScanVerdict;
export 'src/analyzer/qr_scannability_report.dart' show QrScannabilityReport;
export 'src/analyzer/qr_style_change.dart' show QrStyleChange;
export 'src/analyzer/qr_style_fix.dart' show QrStyleFix;
export 'src/analyzer/qr_style_fixer.dart' show QrStyleFixer;
export 'src/analyzer/qr_verification.dart' show QrVerification;
export 'src/analyzer/qr_verifier.dart' show QrVerifier;
export 'src/api/corner_radii.dart' show CornerRadii;
export 'src/api/decoration_pattern.dart' show DecorationPattern;
export 'src/api/eye_shape.dart' show EyeShape;
export 'src/api/eye_style.dart' show EyeStyle;
export 'src/api/layer_role.dart' show LayerRole;
export 'src/api/logo_artwork.dart' show LogoArtwork;
export 'src/api/logo_shape.dart' show LogoShape;
export 'src/api/logo_sizing.dart' show LogoSizing;
export 'src/api/logo_solver.dart' show solveLogo;
export 'src/api/logo_verdict.dart' show LogoVerdict;
export 'src/api/module_shape.dart' show ModuleShape;
export 'src/api/module_style.dart' show ModuleStyle;
export 'src/api/path_verb.dart' show PathVerb;
export 'src/api/qr_background_shape.dart' show QrBackgroundShape;
export 'src/api/qr_color.dart' show QrColor;
export 'src/api/qr_encoder.dart' show QrEncoder;
export 'src/api/qr_export_options.dart' show QrExportOptions;
export 'src/api/qr_geometry.dart' show QrGeometry;
export 'src/api/qr_linear_gradient.dart' show QrLinearGradient;
export 'src/api/qr_logo.dart' show QrLogo;
export 'src/api/qr_logo_solution.dart' show QrLogoSolution;
export 'src/api/qr_path_layer.dart' show QrPathLayer;
export 'src/api/qr_pattern.dart' show QrPattern;
export 'src/api/qr_pattern_style.dart' show QrPatternStyle;
export 'src/api/qr_raster.dart' show QrRaster;
export 'src/api/qr_renderer.dart' show QrRenderer;
export 'src/api/qr_silhouette.dart' show QrSilhouette;
export 'src/api/qr_style.dart' show QrStyle;
export 'src/api/quail_exception.dart' show QuailException;
export 'src/api/silhouette_fit.dart' show SilhouetteFit;
export 'src/api/silhouette_kind.dart' show SilhouetteKind;
export 'src/api/silhouette_placement.dart' show SilhouettePlacement;
export 'src/backup/qr_backup_code.dart' show QrBackupCode;
export 'src/backup/qr_backup_layout.dart' show QrBackupLayout;
export 'src/backup/qr_backup_restorer.dart' show QrBackupRestorer;
export 'src/backup/qr_paper_backup.dart' show QrPaperBackup;
export 'src/batch/qr_batch.dart' show QrBatch;
export 'src/batch/qr_batch_entry.dart' show QrBatchEntry;
export 'src/card/card_pdf.dart' show testCardPdf;
export 'src/card/card_svg.dart' show testCardSvg;
export 'src/card/cell_print.dart' show cardCellPrint;
export 'src/card/qr_card_cell.dart' show QrCardCell;
export 'src/card/qr_card_limits.dart' show QrCardLimits;
export 'src/card/qr_card_phone.dart' show QrCardPhone;
export 'src/card/qr_card_row.dart' show QrCardRow;
export 'src/card/qr_test_card.dart' show QrTestCard;
export 'src/card/scan_card.dart' show scanTestCard;
export 'src/colorin/check_coloring.dart' show checkColoring;
export 'src/colorin/color_in_raster.dart' show colorInRaster;
export 'src/colorin/color_in_svg.dart' show colorInSvg;
export 'src/colorin/qr_color_in_page.dart' show QrColorInPage;
export 'src/colorin/qr_coloring_check.dart' show QrColoringCheck;
export 'src/compress/compress_code.dart' show compressCode;
export 'src/compress/compressed_parser.dart' show CompressedParser;
export 'src/compress/compressed_payload.dart'
    show compressPayload, expandPayload;
export 'src/compress/qr_compression.dart' show QrCompression;
export 'src/compress/qr_dictionary.dart' show QrDictionary;
export 'src/content/contact_format.dart' show ContactFormat;
export 'src/content/content_parser.dart' show ContentParser;
export 'src/content/content_registry.dart'
    show ContentRegistry, maxPayloadLength;
export 'src/content/malformed_reason.dart' show MalformedReason;
export 'src/content/otp_type.dart' show OtpType;
export 'src/content/qr_content.dart'
    show
        CalendarContent,
        ContactContent,
        CryptoPaymentContent,
        DeepLinkContent,
        EmailContent,
        EpcPaymentContent,
        GeoContent,
        MalformedContent,
        OtpAuthContent,
        PhoneContent,
        QrContent,
        SmsContent,
        TextContent,
        UrlContent,
        WifiContent;
export 'src/content/wifi_security.dart' show WifiSecurity;
export 'src/core/core_unavailable.dart' show CoreUnavailableException;
export 'src/core/quail.dart' show Quail;
export 'src/core/quail_backend.dart' show QuailBackend;
export 'src/craft/block_files.dart' show blockCsv, blockJson;
export 'src/craft/block_preview.dart' show blockPreview;
export 'src/craft/brick_files.dart' show brickCsv, brickSvg;
export 'src/craft/brick_plan.dart' show brickPlan;
export 'src/craft/brick_plates.dart' show brickPlates;
export 'src/craft/brick_preview.dart' show brickPreview;
export 'src/craft/qr_brick_part.dart' show QrBrickPart;
export 'src/craft/qr_brick_plan.dart' show QrBrickPlan;
export 'src/craft/qr_stitch_chart.dart' show QrStitchChart;
export 'src/craft/stitch_chart.dart' show stitchChart;
export 'src/craft/stitch_preview.dart' show stitchPreview;
export 'src/craft/stitch_svg.dart' show stitchSvg;
export 'src/curved/qr_angled_warp.dart' show QrAngledWarp;
export 'src/curved/qr_cylinder_warp.dart' show QrCylinderWarp;
export 'src/curved/qr_warp.dart' show QrWarp;
export 'src/curved/qr_warped_code.dart' show QrWarpedCode;
export 'src/curved/warp_code.dart' show warpCode;
export 'src/damage/qr_damage_map.dart' show QrDamageMap;
export 'src/damage/qr_damage_result.dart' show QrDamageResult;
export 'src/damage/scratch_trials.dart' show scratchTest;
export 'src/diff/check_proof.dart' show checkProof;
export 'src/diff/qr_code_diff.dart' show QrCodeDiff;
export 'src/diff/qr_proof_check.dart' show QrProofCheck;
export 'src/doctor/diagnose_scan.dart' show diagnoseScan;
export 'src/doctor/qr_diagnosis.dart' show QrDiagnosis;
export 'src/doctor/qr_finding.dart' show QrFinding;
export 'src/doctor/qr_problem.dart' show QrProblem;
export 'src/eco/eco_code.dart' show ecoCode;
export 'src/eco/ink_coverage.dart' show inkCoverage;
export 'src/eco/qr_eco_code.dart' show QrEcoCode;
export 'src/glyph/glyph_layout.dart' show GlyphPolygon, glyphPolygons;
export 'src/glyph/glyph_svg.dart' show glyphSvg;
export 'src/glyph/qr_glyph.dart' show QrGlyph;
export 'src/glyph/qr_glyph_issue.dart' show QrGlyphIssue;
export 'src/grading/grade_print.dart' show gradePrint;
export 'src/grading/qr_grade.dart' show QrGrade;
export 'src/grading/qr_print_grade.dart' show QrPrintGrade;
export 'src/guard/content_guard.dart' show ContentGuard;
export 'src/guard/guard_code.dart' show GuardCode;
export 'src/guard/guard_finding.dart' show GuardFinding;
export 'src/guard/guard_severity.dart' show GuardSeverity;
export 'src/layers/color_layers.dart' show colorLayers;
export 'src/layers/color_layers_svg.dart' show colorLayersSvg;
export 'src/layers/qr_color_layers.dart' show QrColorLayers;
export 'src/layers/read_color_layers.dart' show readColorLayers;
export 'src/maker/braille_cells.dart' show brailleCells;
export 'src/maker/braille_size.dart' show BrailleSize;
export 'src/maker/maker_files.dart' show outlineDxf, outlineSvg;
export 'src/maker/module_outline.dart' show Outline, moduleOutlines;
export 'src/maker/stl_file.dart' show codeStl;
export 'src/maker/stl_mesh.dart' show Triangle, Vertex, codeMesh;
export 'src/maker/tactile_mesh.dart' show tactileMesh;
export 'src/maker/tactile_stl.dart' show tactileStl;
export 'src/matter/matter_parser.dart' show MatterParser;
export 'src/matter/matter_setup_content.dart' show MatterSetupContent;
export 'src/micro/micro_encoder.dart' show encodeMicro;
export 'src/micro/qr_micro_code.dart' show QrMicroCode;
export 'src/nested/nest_codes.dart' show nestCodes;
export 'src/nested/qr_nested_code.dart' show QrNestedCode;
export 'src/optimize/qr_payload_optimizer.dart' show QrPayloadOptimizer;
export 'src/optimize/qr_payload_suggestion.dart' show QrPayloadSuggestion;
export 'src/overlay/overlay_code.dart' show overlayCode;
export 'src/overlay/overlay_svg.dart' show overlaySvg;
export 'src/overlay/qr_overlay_code.dart' show QrOverlayCode;
export 'src/overlay/read_overlay.dart' show readOverlay;
export 'src/payments/emv_codes.dart' show EmvCodes;
export 'src/payments/emv_merchant_content.dart'
    show EmvMerchantContent, pixGui, promptPayAid;
export 'src/payments/emv_parser.dart' show EmvParser;
export 'src/payments/emv_tlv.dart' show EmvField;
export 'src/payments/swiss_address.dart' show SwissAddress;
export 'src/payments/swiss_checks.dart' show ibanValid, qrrValid, scorValid;
export 'src/payments/swiss_parser.dart' show SwissQrBillParser;
export 'src/payments/swiss_qr_bill.dart' show SwissQrBill;
export 'src/payments/upi_parser.dart' show UpiParser;
export 'src/payments/upi_payment_content.dart' show UpiPaymentContent;
export 'src/picture/picture_code.dart' show pictureCode;
export 'src/picture/qr_picture.dart' show QrPicture;
export 'src/placement/place_code.dart' show placeCode;
export 'src/placement/qr_placement.dart' show QrPlacement;
export 'src/random/qr_color_scheme.dart' show QrColorScheme;
export 'src/random/qr_fill_mode.dart' show QrFillMode;
export 'src/random/qr_random_colors.dart' show QrRandomColors;
export 'src/random/qr_random_look.dart' show QrRandomLook;
export 'src/random/qr_random_look_export.dart' show QrRandomLookExport;
export 'src/random/qr_random_options.dart' show QrRandomOptions;
export 'src/random/qr_random_safety.dart' show QrRandomSafety;
export 'src/random/qr_random_text.dart' show QrRandomText;
export 'src/random/qr_randomizer.dart' show QrRandomizer;
export 'src/reference/ecc_level.dart' show EccLevel;
export 'src/reference/eci_policy.dart' show EciPolicy;
export 'src/reference/encode_error_code.dart' show EncodeErrorCode;
export 'src/reference/encode_exception.dart' show EncodeException;
export 'src/reference/encode_options.dart' show EncodeOptions;
export 'src/reference/qr_code.dart' show QrCode;
export 'src/restore/qr_restoration.dart' show QrRestoration;
export 'src/restore/restore_code.dart' show restoreCode;
export 'src/screen/qr_screen_camera.dart' show QrScreenCamera;
export 'src/screen/qr_screen_frames.dart' show QrScreenFrames;
export 'src/screen/read_screen_code.dart' show readScreenCode;
export 'src/screen/screen_frames.dart' show screenFrames;
export 'src/screen/screen_levels.dart' show screenLevels;
export 'src/screen/screen_light.dart' show maxScreenSwing;
export 'src/simulate/qr_condition.dart' show QrCondition;
export 'src/simulate/qr_simulation.dart' show QrSimulation;
export 'src/simulate/scan_simulator.dart' show simulateScan;
export 'src/sound/qr_sound_reading.dart' show QrSoundReading;
export 'src/sound/qr_sound_room.dart' show QrSoundRoom;
export 'src/sound/qr_sound_twin.dart' show QrSoundTwin;
export 'src/sound/read_sound_twin.dart' show readSoundTwin;
export 'src/sound/wav_samples.dart' show wavSamples;
export 'src/split/qr_split_assembler.dart' show QrSplitAssembler;
export 'src/split/split_symbols.dart' show splitCodes;
export 'src/sticker/qr_sticker_check.dart' show QrStickerCheck;
export 'src/sticker/qr_sticker_reason.dart' show QrStickerReason;
export 'src/stream/qr_data_stream.dart' show QrDataStream;
export 'src/stream/qr_stream_frame.dart' show QrStreamFrame;
export 'src/stream/qr_stream_progress.dart' show QrStreamProgress;
export 'src/stream/qr_stream_receiver.dart' show QrStreamReceiver;
export 'src/tiling/qr_tile_pattern.dart' show QrTilePattern;
export 'src/tiling/qr_tiling.dart' show QrTiling;
export 'src/tiling/tile_pattern.dart' show tilePattern;
export 'src/tiling/tile_raster.dart' show tileRaster;
export 'src/tiling/tile_svg.dart' show tileSvg;
export 'src/watermark/qr_watermark.dart' show QrWatermark;
export 'src/watermark/read_watermark.dart' show readWatermark;
export 'src/watermark/watermark_code.dart'
    show watermarkCapacity, watermarkCode, watermarkRepeats;
export 'src/watermark/watermark_svg.dart' show watermarkSvg;
export 'src/xray/qr_xray.dart' show QrXray;
export 'src/xray/qr_xray_part.dart' show QrXrayPart;
