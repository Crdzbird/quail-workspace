import 'package:quail/src/api/module_role.dart';
import 'package:quail/src/api/qr_roles.dart';
import 'package:quail/src/stream/stream_random.dart';

/// The data modules of a symbol of [version], row by row, each with its
/// whitening bit (ADR 0078): slot i of a message of `bits` bits carries
/// bit i modulo `bits`, flipped by the whitening bit, when it is dark.
List<(int, int, int)> watermarkSlots(int version) {
  final roles = moduleRoles(version);
  final n = roles.size;
  final random = StreamRandom(0x51574D);
  return [
    for (var y = 0; y < n; y++)
      for (var x = 0; x < n; x++)
        if (roles.roleAt(x, y) == ModuleRole.data) (x, y, random.next() >> 31),
  ];
}

/// [message] followed by its CRC-16, as bits, most significant first.
List<int> watermarkBits(List<int> message, int crc) => [
  for (final b in [...message, crc >> 8, crc & 0xFF])
    for (var i = 7; i >= 0; i--) b >> i & 1,
];
