import 'dart:js_interop';

import 'package:quail/src/core/web/quail_module.dart';

/// The generator and reader exports of [QuailModule].
extension QuailModuleCalls on QuailModule {
  /// `qr_encode`.
  @JS('_qr_encode')
  external int qrEncode(int d, int l, int o, int m, int cap, int info);

  /// `qr_geometry_build`.
  @JS('_qr_geometry_build')
  external int qrGeometryBuild(int v, int m, int l, int o, int out);

  /// `qr_roles`.
  @JS('_qr_roles')
  external int qrRoles(int version, int out);

  /// `qr_logo_solve`.
  @JS('_qr_logo_solve')
  external int qrLogoSolve(int v, int ecc, int o, int r, int out);

  /// `qr_export_svg`.
  @JS('_qr_export_svg')
  external int qrExportSvg(int ir, JSBigInt length, int o, int out);

  /// `qr_export_pdf`.
  @JS('_qr_export_pdf')
  external int qrExportPdf(int ir, JSBigInt length, int o, int out);

  /// `qr_rasterize`.
  @JS('_qr_rasterize')
  external int qrRasterize(int ir, JSBigInt l, int p, int w, int h, int out);

  /// `qr_analyze`.
  @JS('_qr_analyze')
  external int qrAnalyze(
    int v,
    int ecc,
    int m,
    int hidden,
    int ir,
    JSBigInt length,
    int out,
  );

  /// `qr_envelope_check`.
  @JS('_qr_envelope_check')
  external int qrEnvelopeCheck(int options, int input, int out);

  /// `qr_read`.
  @JS('_qr_read')
  external int qrRead(int frame, int options, int out);

  /// `qr_measure`.
  @JS('_qr_measure')
  external int qrMeasure(int frame, int out);
}
