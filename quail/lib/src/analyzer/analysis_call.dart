import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/analyzer/qr_scan_check.dart';
import 'package:quail/src/analyzer/qr_scan_flag.dart';
import 'package:quail/src/analyzer/qr_scan_reason.dart';
import 'package:quail/src/analyzer/qr_scannability_report.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/native/analysis_struct.dart';
import 'package:quail/src/native/analyzer_native.dart';
import 'package:quail/src/native/check_struct.dart';
import 'package:quail/src/reference/qr_code.dart';

const List<QrScanFlag> _coreFlags = [
  QrScanFlag.quietZoneBelowIso,
  QrScanFlag.hiddenModules,
  QrScanFlag.outline,
];

Pointer<Uint8> _copy(Arena arena, List<int> bytes) {
  final out = arena<Uint8>(bytes.length + 1);
  out.asTypedList(bytes.length).setAll(0, bytes);
  return out;
}

QrScanReason _reason(QrScanCheck check, CheckStruct c) {
  final scale = check == QrScanCheck.format ? 1.0 : 1000.0;
  return QrScanReason(
    check: check,
    value: c.value / scale,
    ideal: c.ideal / scale,
    warn: c.warn / scale,
    fail: c.fail / scale,
    margin: c.margin,
  );
}

/// Runs the core analyzer on [geometry], drawn from [code] with the
/// excavation [hidden] (ADR 0022); an empty mask means none.
QrScannabilityReport analyzeGeometry(
  QrCode code,
  QrGeometry geometry,
  Uint8List? hidden,
) => using((arena) {
  ensureAbi();
  final cells = code.size * code.size;
  final mask = hidden == null || hidden.isEmpty ? null : hidden;
  if (code.modules.length != cells || (mask != null && mask.length != cells)) {
    throw ArgumentError('modules and hidden need one byte per module');
  }
  final out = arena<AnalysisStruct>();
  out.ref.structSize = sizeOf<AnalysisStruct>();
  final status = qrAnalyze(
    code.version,
    code.ecc.index,
    _copy(arena, code.modules),
    mask == null ? nullptr : _copy(arena, mask),
    _copy(arena, geometry.ir),
    geometry.ir.length,
    out,
  );
  checkStatus(status, 'analyze');
  final r = out.ref;
  return QrScannabilityReport(
    [
      for (var i = 0; i < coreCheckCount; i++)
        _reason(QrScanCheck.values[i], r.checks[i]),
    ],
    flags: {
      for (final (i, flag) in _coreFlags.indexed)
        if (r.flags & (1 << i) != 0) flag,
    },
    wrongModules: r.wrongModules,
    hiddenModules: r.hiddenModules,
  );
});
