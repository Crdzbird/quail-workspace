/// QR code generation on a deterministic C++20 core: encoding, styled
/// vector geometry, SVG and PDF export and rasterizing.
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
export 'src/native/abi.dart'
    show quailAbiCompatible, quailAbiMajor, quailAbiVersion, quailHasReader;
export 'src/reference/ecc_level.dart' show EccLevel;
export 'src/reference/eci_policy.dart' show EciPolicy;
export 'src/reference/encode_error_code.dart' show EncodeErrorCode;
export 'src/reference/encode_exception.dart' show EncodeException;
export 'src/reference/encode_options.dart' show EncodeOptions;
export 'src/reference/qr_code.dart' show QrCode;
