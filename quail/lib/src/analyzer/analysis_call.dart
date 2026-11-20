import 'dart:typed_data';

import 'package:quail/src/analyzer/qr_scan_check.dart';
import 'package:quail/src/analyzer/qr_scan_flag.dart';
import 'package:quail/src/analyzer/qr_scan_reason.dart';
import 'package:quail/src/analyzer/qr_scannability_report.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/struct_ref.dart';
import 'package:quail/src/core/structs_export.dart';
import 'package:quail/src/reference/qr_code.dart';

const List<QrScanFlag> _coreFlags = [
  QrScanFlag.quietZoneBelowIso,
  QrScanFlag.hiddenModules,
  QrScanFlag.outline,
];

QrScanReason _reason(QrScanCheck check, StructRef c) {
  final scale = check == QrScanCheck.format ? 1.0 : 1000.0;
  return QrScanReason(
    check: check,
    value: c.getI32('value') / scale,
    ideal: c.getI32('ideal') / scale,
    warn: c.getI32('warn') / scale,
    fail: c.getI32('fail') / scale,
    margin: c.getI32('margin'),
  );
}

/// Runs the core analyzer on [geometry], drawn from [code] with the
/// excavation [hidden] (ADR 0022); an empty mask means none.
QrScannabilityReport analyzeGeometry(
  QrCode code,
  QrGeometry geometry,
  Uint8List? hidden,
) => withCore((arena) {
  final cells = code.size * code.size;
  final mask = hidden == null || hidden.isEmpty ? null : hidden;
  if (code.modules.length != cells || (mask != null && mask.length != cells)) {
    throw ArgumentError('modules and hidden need one byte per module');
  }
  final r = arena.struct(analysisStruct);
  final status = arena.calls.analyze(
    code.version,
    code.ecc.index,
    arena.bytes(code.modules),
    mask == null ? 0 : arena.bytes(mask),
    arena.bytes(geometry.ir),
    geometry.ir.length,
    r.address,
  );
  checkStatus(status, 'analyze');
  final flags = r.getU32('flags');
  return QrScannabilityReport(
    [
      for (var i = 0; i < coreCheckCount; i++)
        _reason(QrScanCheck.values[i], r.at('checks', i)),
    ],
    flags: {
      for (final (i, flag) in _coreFlags.indexed)
        if (flags & (1 << i) != 0) flag,
    },
    wrongModules: r.getI32('wrong_modules'),
    hiddenModules: r.getI32('hidden_modules'),
  );
});
