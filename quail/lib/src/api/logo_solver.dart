import 'dart:typed_data';

import 'package:quail/src/api/logo_sizing.dart';
import 'package:quail/src/api/logo_verdict.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_logo_solution.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/core_buffer.dart';
import 'package:quail/src/core/structs_style.dart';
import 'package:quail/src/reference/qr_code.dart';

int _u(double modules) => (modules * unitsPerModule).round();

/// Checks [spec] against the error correction budget of [code] (R5); a
/// share logo is resolved to modules for [code] first.
///
/// Throws a `QuailException` for invalid sizes or budgets.
QrLogoSolution solveLogo(QrCode code, QrLogo spec) => withCore((arena) {
  final logo = spec.forSymbol(code.size);
  final options = arena.struct(logoOptionsStruct)
    ..setI32('center_x', _u(logo.centerX ?? code.size / 2))
    ..setI32('center_y', _u(logo.centerY ?? code.size / 2))
    ..setI32('width', _u(logo.width))
    ..setI32('height', _u(logo.height))
    ..setI32('shape', logo.shape.index)
    ..setI32('corner_radius', _u(logo.cornerRadius))
    ..setI32('padding', _u(logo.padding))
    ..setI32('budget_numerator', (logo.budget * 1000).round())
    ..setI32('budget_denominator', 1000)
    ..setI32('keep_alignment', logo.keepAlignment ? 1 : 0);
  final art = logo.artwork;
  if (art != null) {
    options
      ..setPointer('artwork', arena.bytes(art.cells))
      ..setI32('artwork_width', art.width)
      ..setI32('artwork_height', art.height);
  }
  final r = arena.struct(logoResultStruct);
  final out = arena.slot();
  final status = arena.calls.logoSolve(
    code.version,
    code.ecc.index,
    options.address,
    r.address,
    out,
  );
  checkStatus(status, 'logo');
  final hidden = arena.memory.getPointer(out);
  return QrLogoSolution(
    verdict: LogoVerdict.values[r.getI32('verdict')],
    hidden: hidden == 0 ? Uint8List(0) : takeBuffer(arena.calls, hidden),
    worstAffected: r.getI32('worst_affected'),
    allowed: r.getI32('allowed'),
    maxWidth: r.getI32('max_width') / unitsPerModule,
    maxHeight: r.getI32('max_height') / unitsPerModule,
    keptAlignment: r.getI32('kept_alignment'),
  );
});
