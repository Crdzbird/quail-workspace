@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:quail/src/native/logo_options_struct.dart';
import 'package:quail/src/native/logo_result_struct.dart';

/// Checks a logo against the error correction budget; see `qr_logo_solve`.
@Native<
  Int32 Function(
    Int32,
    Int32,
    Pointer<LogoOptionsStruct>,
    Pointer<LogoResultStruct>,
    Pointer<Pointer<Void>>,
  )
>(symbol: 'qr_logo_solve', isLeaf: true)
external int qrLogoSolve(
  int version,
  int ecc,
  Pointer<LogoOptionsStruct> options,
  Pointer<LogoResultStruct> result,
  Pointer<Pointer<Void>> outHidden,
);
