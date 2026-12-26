import 'dart:typed_data';

import 'package:quail/src/maker/stl_bytes.dart';
import 'package:quail/src/maker/stl_mesh.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] as a binary STL file for 3D printing (ADR 0057), see `codeMesh`.
Uint8List codeStl(
  QrCode code, {
  double moduleMm = 2,
  double baseMm = 2,
  double raiseMm = 1,
  int quietZone = 4,
}) => stlBytes(
  codeMesh(
    code,
    moduleMm: moduleMm,
    baseMm: baseMm,
    raiseMm: raiseMm,
    quietZone: quietZone,
  ),
  'quail QR code, binary STL',
);
