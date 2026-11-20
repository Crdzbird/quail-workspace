/// The quail reader: frames and frame sources, pipelines, results,
/// tracking, quality hints and overlay geometry. Also exported by `package:quail/quail.dart`.
library;

export 'src/geometry/corner_smoother.dart' show CornerSmoother;
export 'src/geometry/one_euro_filter.dart' show OneEuroFilter;
export 'src/geometry/qr_fit.dart' show QrFit;
export 'src/geometry/qr_homography.dart' show QrHomography;
export 'src/geometry/qr_viewport.dart' show QrViewport;
export 'src/reader/code_geometry.dart'
    show moduleSize, perspectiveRatio, sideLengths;
export 'src/reader/frame_decoder.dart' show decodeFrame;
export 'src/reader/frame_view.dart' show FrameView;
export 'src/reader/measure_frame.dart' show measureFrame;
export 'src/reader/qr_binarizer.dart' show QrBinarizer;
export 'src/reader/qr_content_type.dart' show QrContentType;
export 'src/reader/qr_format.dart' show QrFormat;
export 'src/reader/qr_frame_quality.dart' show QrFrameQuality;
export 'src/reader/qr_hint_policy.dart' show QrHintPolicy;
export 'src/reader/qr_pixel_format.dart' show QrPixelFormat;
export 'src/reader/qr_point.dart' show QrPoint;
export 'src/reader/qr_read_error.dart' show QrReadError;
export 'src/reader/qr_read_options.dart' show QrReadOptions;
export 'src/reader/qr_read_pipeline.dart' show QrReadPipeline;
export 'src/reader/qr_read_result.dart' show QrReadResult;
export 'src/reader/qr_reader_backend.dart' show QrReaderBackend;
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
export 'src/reader/scan_hint.dart' show ScanHint;
export 'src/reader/scan_hint_advisor.dart' show ScanHintAdvisor;
export 'src/reader/scan_tracker.dart' show ScanTracker;
export 'src/reader/select_results.dart'
    show resultArea, resultCenter, resultKey, selectResults;
export 'src/reader/tracked_code.dart' show TrackedCode;
export 'src/source/focus_control.dart' show FocusControl;
export 'src/source/frame_source.dart' show FrameSource;
export 'src/source/freeze_control.dart' show FreezeControl;
export 'src/source/lens_control.dart' show LensControl;
export 'src/source/qr_lens.dart' show QrLens;
export 'src/source/qr_lens_facing.dart' show QrLensFacing;
export 'src/source/qr_lens_type.dart' show QrLensType;
export 'src/source/torch_control.dart' show TorchControl;
export 'src/source/zoom_control.dart' show ZoomControl;
