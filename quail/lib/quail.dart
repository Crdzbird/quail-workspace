/// QR code generation and reading on a deterministic C++20 core: encoding,
/// styled vector geometry, SVG and PDF export, rasterizing, and a headless
/// reader with configurable pipelines and cross-frame tracking.
library;

export 'src/api/corner_radii.dart' show CornerRadii;
export 'src/api/eye_shape.dart' show EyeShape;
export 'src/api/eye_style.dart' show EyeStyle;
export 'src/api/layer_role.dart' show LayerRole;
export 'src/api/logo_shape.dart' show LogoShape;
export 'src/api/logo_solver.dart' show solveLogo;
export 'src/api/logo_verdict.dart' show LogoVerdict;
export 'src/api/module_role.dart' show ModuleRole;
export 'src/api/module_shape.dart' show ModuleShape;
export 'src/api/module_style.dart' show ModuleStyle;
export 'src/api/path_verb.dart' show PathVerb;
export 'src/api/qr_color.dart' show QrColor;
export 'src/api/qr_encoder.dart' show QrEncoder;
export 'src/api/qr_export_options.dart' show QrExportOptions;
export 'src/api/qr_geometry.dart' show QrGeometry, readGeometry;
export 'src/api/qr_logo.dart' show QrLogo;
export 'src/api/qr_logo_solution.dart' show QrLogoSolution;
export 'src/api/qr_path_layer.dart' show QrPathLayer;
export 'src/api/qr_raster.dart' show QrRaster;
export 'src/api/qr_renderer.dart' show QrRenderer;
export 'src/api/qr_roles.dart' show QrRoles, moduleRoles;
export 'src/api/qr_style.dart' show QrStyle;
export 'src/api/quail_exception.dart' show QuailException;
export 'src/api/silhouette.dart' show Silhouette;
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
export 'src/guard/checksums.dart' show validBech32, validBic, validIban;
export 'src/guard/content_guard.dart' show ContentGuard;
export 'src/guard/guard_code.dart' show GuardCode;
export 'src/guard/guard_finding.dart' show GuardFinding;
export 'src/guard/guard_severity.dart' show GuardSeverity;
export 'src/native/abi.dart'
    show quailAbiCompatible, quailAbiMajor, quailAbiVersion, quailHasReader;
export 'src/reader/frame_decoder.dart' show decodeFrame;
export 'src/reader/frame_view.dart' show FrameView;
export 'src/reader/qr_binarizer.dart' show QrBinarizer;
export 'src/reader/qr_content_type.dart' show QrContentType;
export 'src/reader/qr_format.dart' show QrFormat;
export 'src/reader/qr_pixel_format.dart' show QrPixelFormat;
export 'src/reader/qr_point.dart' show QrPoint;
export 'src/reader/qr_read_error.dart' show QrReadError;
export 'src/reader/qr_read_options.dart' show QrReadOptions;
export 'src/reader/qr_read_pipeline.dart' show QrReadPipeline;
export 'src/reader/qr_read_result.dart' show QrReadResult;
export 'src/reader/qr_rect.dart' show QrRect;
export 'src/reader/qr_scan_frame.dart' show QrScanFrame;
export 'src/reader/qr_scan_policy.dart' show QrScanPolicy;
export 'src/reader/qr_selection.dart' show QrSelection;
export 'src/reader/qr_selection_kind.dart' show QrSelectionKind;
export 'src/reader/qr_structured_append.dart' show QrStructuredAppend;
export 'src/reader/qr_symbol_info.dart' show QrSymbolInfo;
export 'src/reader/quail_reader.dart' show QrImageDecoder, QuailReader;
export 'src/reader/scan_event.dart'
    show CodeAppeared, CodeLost, CodeUpdated, FrameScanned, ScanEvent;
export 'src/reader/scan_events.dart' show scanEvents;
export 'src/reader/scan_tracker.dart' show ScanTracker;
export 'src/reader/select_results.dart'
    show resultArea, resultCenter, resultKey, selectResults;
export 'src/reader/tracked_code.dart' show TrackedCode;
export 'src/reference/ecc_level.dart' show EccLevel;
export 'src/reference/eci_policy.dart' show EciPolicy;
export 'src/reference/encode_error_code.dart' show EncodeErrorCode;
export 'src/reference/encode_exception.dart' show EncodeException;
export 'src/reference/encode_options.dart' show EncodeOptions;
export 'src/reference/qr_code.dart' show QrCode;
