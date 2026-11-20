import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/core_memory.dart';
import 'package:quail/src/core/native/ffi_bindings_core.dart';
import 'package:quail/src/core/native/ffi_bindings_io.dart';
import 'package:quail/src/core/native/ffi_memory.dart';

/// The core as a native library bound with `dart:ffi`.
final class FfiCalls implements CoreCalls {
  /// The native core.
  const factory() = FfiCalls._;

  const new _();

  @override
  CoreMemory get memory => const FfiMemory();

  @override
  int abiVersion() => qrAbiVersion();

  @override
  int hasReader() => qrHasReader();

  @override
  int statusMessage(int status) => qrStatusMessage(status);

  @override
  int bufferData(int buffer) => qrBufferData(buffer);

  @override
  int bufferSize(int buffer) => qrBufferSize(buffer);

  @override
  void bufferFree(int buffer) => qrBufferFree(buffer);

  @override
  int encode(int d, int l, int o, int m, int c, int i) =>
      qrEncode(d, l, o, m, c, i);

  @override
  int geometryBuild(int v, int m, int l, int o, int out) =>
      qrGeometryBuild(v, m, l, o, out);

  @override
  int roles(int version, int out) => qrRoles(version, out);

  @override
  int logoSolve(int v, int e, int o, int r, int out) =>
      qrLogoSolve(v, e, o, r, out);

  @override
  int exportSvg(int ir, int l, int o, int out) => qrExportSvg(ir, l, o, out);

  @override
  int exportPdf(int ir, int l, int o, int out) => qrExportPdf(ir, l, o, out);

  @override
  int rasterize(int ir, int l, int p, int w, int h, int out) =>
      qrRasterize(ir, l, p, w, h, out);

  @override
  int analyze(int v, int e, int m, int h, int ir, int l, int out) =>
      qrAnalyze(v, e, m, h, ir, l, out);

  @override
  int envelopeCheck(int o, int i, int out) => qrEnvelopeCheck(o, i, out);

  @override
  int read(int frame, int options, int out) => qrRead(frame, options, out);

  @override
  int measure(int frame, int out) => qrMeasure(frame, out);
}
