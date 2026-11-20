@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:quail/src/native/analysis_struct.dart';
import 'package:quail/src/native/envelope_input_struct.dart';
import 'package:quail/src/native/geometry_options_struct.dart';

/// Analyzes drawn geometry; see `qr_analyze`.
@Native<
  Int32 Function(
    Int32,
    Int32,
    Pointer<Uint8>,
    Pointer<Uint8>,
    Pointer<Uint8>,
    Int64,
    Pointer<AnalysisStruct>,
  )
>(symbol: 'qr_analyze')
external int qrAnalyze(
  int version,
  int ecc,
  Pointer<Uint8> modules,
  Pointer<Uint8> hidden,
  Pointer<Uint8> ir,
  int irLength,
  Pointer<AnalysisStruct> out,
);

/// Checks a style against the safe envelope; see `qr_envelope_check`.
@Native<
  Int32 Function(
    Pointer<GeometryOptionsStruct>,
    Pointer<EnvelopeInputStruct>,
    Pointer<Uint32>,
  )
>(symbol: 'qr_envelope_check', isLeaf: true)
external int qrEnvelopeCheck(
  Pointer<GeometryOptionsStruct> options,
  Pointer<EnvelopeInputStruct> input,
  Pointer<Uint32> outViolations,
);
