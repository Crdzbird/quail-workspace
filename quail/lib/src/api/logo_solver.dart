import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/api/logo_verdict.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_logo_solution.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/native/logo_native.dart';
import 'package:quail/src/native/logo_options_struct.dart';
import 'package:quail/src/native/logo_result_struct.dart';
import 'package:quail/src/native/native_buffer.dart';
import 'package:quail/src/reference/qr_code.dart';

int _u(double modules) => (modules * unitsPerModule).round();

/// Checks [logo] against the error correction budget of [code] (R5).
///
/// Throws a `QuailException` for invalid sizes or budgets.
QrLogoSolution solveLogo(QrCode code, QrLogo logo) => using((arena) {
  ensureAbi();
  final options = arena<LogoOptionsStruct>();
  options.ref
    ..structSize = sizeOf<LogoOptionsStruct>()
    ..centerX = _u(logo.centerX ?? code.size / 2)
    ..centerY = _u(logo.centerY ?? code.size / 2)
    ..width = _u(logo.width)
    ..height = _u(logo.height)
    ..shape = logo.shape.index
    ..cornerRadius = _u(logo.cornerRadius)
    ..padding = _u(logo.padding)
    ..budgetNumerator = (logo.budget * 1000).round()
    ..budgetDenominator = 1000
    ..keepAlignment = logo.keepAlignment ? 1 : 0;
  final result = arena<LogoResultStruct>();
  result.ref.structSize = sizeOf<LogoResultStruct>();
  final out = arena<Pointer<Void>>();
  final status = qrLogoSolve(
    code.version,
    code.ecc.index,
    options,
    result,
    out,
  );
  checkStatus(status, 'logo');
  final r = result.ref;
  return QrLogoSolution(
    verdict: LogoVerdict.values[r.verdict],
    hidden: out.value == nullptr ? Uint8List(0) : copyBuffer(out.value),
    worstAffected: r.worstAffected,
    allowed: r.allowed,
    maxWidth: r.maxWidth / unitsPerModule,
    maxHeight: r.maxHeight / unitsPerModule,
    keptAlignment: r.keptAlignment,
  );
});
