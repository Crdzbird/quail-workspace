@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:quail/src/native/export_options_struct.dart';

/// Writes path IR as SVG; see `qr_export_svg` in quail.h.
@Native<
  Int32 Function(
    Pointer<Uint8>,
    Int64,
    Pointer<ExportOptionsStruct>,
    Pointer<Pointer<Void>>,
  )
>(symbol: 'qr_export_svg', isLeaf: true)
external int qrExportSvg(
  Pointer<Uint8> ir,
  int irLength,
  Pointer<ExportOptionsStruct> options,
  Pointer<Pointer<Void>> out,
);

/// Writes path IR as PDF; see `qr_export_pdf` in quail.h.
@Native<
  Int32 Function(
    Pointer<Uint8>,
    Int64,
    Pointer<ExportOptionsStruct>,
    Pointer<Pointer<Void>>,
  )
>(symbol: 'qr_export_pdf', isLeaf: true)
external int qrExportPdf(
  Pointer<Uint8> ir,
  int irLength,
  Pointer<ExportOptionsStruct> options,
  Pointer<Pointer<Void>> out,
);

/// Rasterizes path IR; see `qr_rasterize` in quail.h.
@Native<
  Int32 Function(
    Pointer<Uint8>,
    Int64,
    Int32,
    Pointer<Int32>,
    Pointer<Int32>,
    Pointer<Pointer<Void>>,
  )
>(symbol: 'qr_rasterize', isLeaf: true)
external int qrRasterize(
  Pointer<Uint8> ir,
  int irLength,
  int pixelsPerModule,
  Pointer<Int32> width,
  Pointer<Int32> height,
  Pointer<Pointer<Void>> out,
);
