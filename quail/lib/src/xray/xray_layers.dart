import 'dart:typed_data';

import 'package:quail/src/api/module_role.dart';
import 'package:quail/src/api/qr_roles.dart';
import 'package:quail/src/damage/codeword_blocks.dart';
import 'package:quail/src/reference/placement.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/symbol_geometry.dart';
import 'package:quail/src/xray/qr_xray_part.dart';

/// Per module of an X-ray, row-major: the part, the codeword index in
/// placement order (-1 for none), its block (-1), the bit within it (7
/// the most significant) and whether the mask inverted the module.
typedef XrayLayers = ({
  Uint8List parts,
  Int16List codewords,
  Int16List blocks,
  Uint8List bits,
  Uint8List masked,
});

QrXrayPart _part(ModuleRole role, int word, int dataCount) => switch (role) {
  ModuleRole.finderFrame || ModuleRole.finderBall => QrXrayPart.finder,
  ModuleRole.separator => QrXrayPart.separator,
  ModuleRole.timing => QrXrayPart.timing,
  ModuleRole.alignmentFrame || ModuleRole.alignmentBall => QrXrayPart.alignment,
  ModuleRole.format => QrXrayPart.format,
  ModuleRole.version => QrXrayPart.version,
  ModuleRole.darkModule => QrXrayPart.darkModule,
  ModuleRole.data when word < 0 => QrXrayPart.remainder,
  ModuleRole.data when word < dataCount => QrXrayPart.data,
  ModuleRole.data => QrXrayPart.errorCorrection,
};

/// Classifies every module of [code] from the core's module roles.
XrayLayers xrayLayers(QrCode code) {
  final roles = moduleRoles(code.version);
  final n = code.size;
  final dataCount = numDataCodewords(code.ecc, code.version);
  final layers = (
    parts: Uint8List(n * n),
    codewords: Int16List(n * n)..fillRange(0, n * n, -1),
    blocks: Int16List(n * n)..fillRange(0, n * n, -1),
    bits: Uint8List(n * n),
    masked: Uint8List(n * n),
  );
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final i = y * n + x;
      final role = roles.roleAt(x, y);
      final word = role == ModuleRole.data ? roles.codewordAt(x, y) : -1;
      layers.parts[i] = _part(role, word, dataCount).index;
      if (role != ModuleRole.data) {
        continue;
      }
      layers.masked[i] = maskInverts(code.mask, x, y) ? 1 : 0;
      if (word < 0) {
        continue;
      }
      layers.codewords[i] = word;
      layers.blocks[i] = blockOfCodeword(word, code.version, code.ecc);
      layers.bits[i] = roles.bitAt(x, y);
    }
  }
  return layers;
}
