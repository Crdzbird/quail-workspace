import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/core_memory.dart';
import 'package:quail/src/core/web/js_numbers.dart';
import 'package:quail/src/core/web/quail_module.dart';
import 'package:quail/src/core/web/quail_module_calls.dart';
import 'package:quail/src/core/web/wasm_memory.dart';

/// The core as the WASM module in this page (ADR 0023).
final class WasmCalls implements CoreCalls {
  /// The core in [module].
  const factory(QuailModule module) = WasmCalls._;

  const new _(this.module);

  /// The Emscripten module.
  final QuailModule module;

  @override
  CoreMemory get memory => WasmMemory(module);

  @override
  int abiVersion() => module.qrAbiVersion();

  @override
  int hasReader() => module.qrHasReader();

  @override
  int statusMessage(int status) => module.qrStatusMessage(status);

  @override
  int bufferData(int buffer) => module.qrBufferData(buffer);

  @override
  int bufferSize(int buffer) => fromBigInt(module.qrBufferSize(buffer));

  @override
  void bufferFree(int buffer) => module.qrBufferFree(buffer);

  @override
  int encode(int d, int l, int o, int m, int c, int i) =>
      module.qrEncode(d, l, o, m, c, i);

  @override
  int geometryBuild(int v, int m, int l, int o, int out) =>
      module.qrGeometryBuild(v, m, l, o, out);

  @override
  int roles(int version, int out) => module.qrRoles(version, out);

  @override
  int logoSolve(int v, int e, int o, int r, int out) =>
      module.qrLogoSolve(v, e, o, r, out);

  @override
  int exportSvg(int ir, int l, int o, int out) =>
      module.qrExportSvg(ir, toBigInt(l), o, out);

  @override
  int exportPdf(int ir, int l, int o, int out) =>
      module.qrExportPdf(ir, toBigInt(l), o, out);

  @override
  int rasterize(int ir, int l, int p, int w, int h, int out) =>
      module.qrRasterize(ir, toBigInt(l), p, w, h, out);

  @override
  int analyze(int v, int e, int m, int h, int ir, int l, int out) =>
      module.qrAnalyze(v, e, m, h, ir, toBigInt(l), out);

  @override
  int envelopeCheck(int o, int i, int out) => module.qrEnvelopeCheck(o, i, out);

  @override
  int read(int frame, int options, int out) =>
      module.qrRead(frame, options, out);

  @override
  int measure(int frame, int out) => module.qrMeasure(frame, out);
}
