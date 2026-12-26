/// Parts of quail that its sibling packages (quail_flutter, quail_web,
/// quail_camera, quail_cli) build on. Not part of the public API:
/// anything here may change in any release, so apps should not import it
/// (ADR 0032).
library;

export 'src/analyzer/envelope_warning.dart' show debugReportEnvelope;
export 'src/api/module_role.dart' show ModuleRole;
export 'src/api/qr_roles.dart' show QrRoles, moduleRoles;
export 'src/geometry/qr_homography.dart' show QrHomography;
export 'src/pdf/pdf_objects.dart' show PdfObjects, pdfText;
export 'src/reader/select_results.dart' show resultCenter;
