import 'dart:typed_data';

import 'package:quail/src/maker/stl_bytes.dart';
import 'package:quail/src/maker/tactile_mesh.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] with [label] in braille as a binary STL file for 3D printing
/// (ADR 0067), see `tactileMesh`.
Uint8List tactileStl(
  QrCode code,
  String label, {
  double moduleMm = 2,
  double baseMm = 2,
  double raiseMm = 1,
  int quietZone = 4,
}) => stlBytes(
  tactileMesh(
    code,
    label,
    moduleMm: moduleMm,
    baseMm: baseMm,
    raiseMm: raiseMm,
    quietZone: quietZone,
  ),
  'quail tactile QR code, binary STL',
);
