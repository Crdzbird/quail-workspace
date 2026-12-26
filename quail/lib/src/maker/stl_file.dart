import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/maker/stl_mesh.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] as a binary STL file for 3D printing (ADR 0057), see `codeMesh`.
Uint8List codeStl(
  QrCode code, {
  double moduleMm = 2,
  double baseMm = 2,
  double raiseMm = 1,
  int quietZone = 4,
}) {
  final mesh = codeMesh(
    code,
    moduleMm: moduleMm,
    baseMm: baseMm,
    raiseMm: raiseMm,
    quietZone: quietZone,
  );
  final data = ByteData(84 + 50 * mesh.length)
    ..setUint32(80, mesh.length, Endian.little);
  var at = 84;
  for (final (a, b, c) in mesh) {
    final (ux, uy, uz) = (b.$1 - a.$1, b.$2 - a.$2, b.$3 - a.$3);
    final (vx, vy, vz) = (c.$1 - a.$1, c.$2 - a.$2, c.$3 - a.$3);
    final (nx, ny, nz) = (
      uy * vz - uz * vy,
      uz * vx - ux * vz,
      ux * vy - uy * vx,
    );
    final length = sqrt(nx * nx + ny * ny + nz * nz);
    final n = (nx / length, ny / length, nz / length);
    for (final v in [n, a, b, c]) {
      data
        ..setFloat32(at, v.$1, Endian.little)
        ..setFloat32(at + 4, v.$2, Endian.little)
        ..setFloat32(at + 8, v.$3, Endian.little);
      at += 12;
    }
    at += 2;
  }
  final header = 'quail QR code, binary STL'.codeUnits;
  final bytes = data.buffer.asUint8List()..setRange(0, header.length, header);
  return bytes;
}
