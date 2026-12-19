@DefaultAsset('package:quail/src/core/native/ffi_bindings_core.dart')
library;

import 'dart:ffi';

/// `qr_export_svg`.
@Native<Int32 Function(IntPtr, Int64, IntPtr, IntPtr)>(
  symbol: 'qr_export_svg',
  isLeaf: true,
)
external int qrExportSvg(int ir, int length, int options, int out);

/// `qr_export_pdf`.
@Native<Int32 Function(IntPtr, Int64, IntPtr, IntPtr)>(
  symbol: 'qr_export_pdf',
  isLeaf: true,
)
external int qrExportPdf(int ir, int length, int options, int out);

/// `qr_rasterize`.
@Native<Int32 Function(IntPtr, Int64, Int32, IntPtr, IntPtr, IntPtr)>(
  symbol: 'qr_rasterize',
  isLeaf: true,
)
external int qrRasterize(int ir, int length, int ppm, int w, int h, int out);

/// `qr_analyze`.
@Native<Int32 Function(Int32, Int32, IntPtr, IntPtr, IntPtr, Int64, IntPtr)>(
  symbol: 'qr_analyze',
)
external int qrAnalyze(
  int version,
  int ecc,
  int modules,
  int hidden,
  int ir,
  int length,
  int out,
);

/// `qr_envelope_check`.
@Native<Int32 Function(IntPtr, IntPtr, IntPtr)>(
  symbol: 'qr_envelope_check',
  isLeaf: true,
)
external int qrEnvelopeCheck(int options, int input, int out);

/// `qr_read`.
@Native<Int32 Function(IntPtr, IntPtr, IntPtr)>(symbol: 'qr_read')
external int qrRead(int frame, int options, int out);

/// `qr_measure`.
@Native<Int32 Function(IntPtr, IntPtr)>(symbol: 'qr_measure')
external int qrMeasure(int frame, int out);
