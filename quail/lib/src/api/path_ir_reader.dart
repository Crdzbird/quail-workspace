import 'dart:typed_data';

import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/path_verb.dart';
import 'package:quail/src/api/qr_path_layer.dart';

const List<int> _magic = [0x51, 0x50, 0x49, 0x52];

QrPathLayer _layer(Uint8List bytes, ByteData data, int at) {
  final role = data.getUint16(at, Endian.little);
  final flags = data.getUint16(at + 2, Endian.little);
  final subpaths = data.getUint32(at + 4, Endian.little);
  final verbCount = data.getUint32(at + 8, Endian.little);
  final pointCount = data.getUint32(at + 12, Endian.little);
  final groupsAt = data.getUint32(at + 16, Endian.little);
  final verbsAt = data.getUint32(at + 20, Endian.little);
  final pointsAt = data.getUint32(at + 24, Endian.little);
  final inRange =
      groupsAt % 4 == 0 &&
      verbsAt % 4 == 0 &&
      pointsAt % 4 == 0 &&
      groupsAt + 2 * subpaths <= bytes.length &&
      verbsAt + verbCount <= bytes.length &&
      pointsAt + 8 * pointCount <= bytes.length;
  if (!inRange) {
    throw const FormatException('Path IR offsets out of range.');
  }
  final verbs = Uint8List.sublistView(bytes, verbsAt, verbsAt + verbCount);
  var points = 0;
  for (final v in verbs) {
    if (v >= PathVerb.values.length) {
      throw const FormatException('Unknown path verb in path IR.');
    }
    points += PathVerb.values[v].pointCount;
  }
  if (role >= LayerRole.values.length || flags > 3 || points != pointCount) {
    throw const FormatException('Inconsistent path IR layer.');
  }
  return QrPathLayer(
    role: LayerRole.values[role],
    verbs: verbs,
    points: Int32List.sublistView(bytes, pointsAt, pointsAt + 8 * pointCount),
    groups: Uint16List.sublistView(bytes, groupsAt, groupsAt + 2 * subpaths),
    nonZero: flags & 1 != 0,
    palette: flags & 2 != 0,
  );
}

/// Reads the layers of a path IR buffer (ADR 0006) as views into [source].
///
/// A buffer that does not start on a 4-byte boundary is copied first.
/// Throws a [FormatException] for anything that is not a version 1 path
/// IR. Assumes a little-endian host, as every supported platform is.
({
  int width,
  int height,
  List<QrPathLayer> layers,
  QrPathLayer? outline,
  ({int x, int y})? symbol,
})
readPathIr(Uint8List source) {
  final bytes = source.offsetInBytes % 4 == 0
      ? source
      : Uint8List.fromList(source);
  final data = ByteData.sublistView(bytes);
  final valid =
      bytes.length >= 32 &&
      List.generate(4, (i) => bytes[i]).join() == _magic.join() &&
      data.getUint16(4, Endian.little) == 1 &&
      data.getInt32(8, Endian.little) == 1024 &&
      data.getUint32(24, Endian.little) == bytes.length;
  final count = valid ? data.getUint32(20, Endian.little) : 0;
  if (!valid ||
      count > LayerRole.values.length ||
      32 + 32 * count > bytes.length) {
    throw const FormatException('Not a quail path IR buffer.');
  }
  final all = [
    for (var i = 0; i < count; i++) _layer(bytes, data, 32 + 32 * i),
  ];
  final outlines = all.where((l) => l.role == LayerRole.outline).toList();
  if (outlines.length > 1) {
    throw const FormatException('More than one outline in path IR.');
  }
  return (
    width: data.getInt32(12, Endian.little),
    height: data.getInt32(16, Endian.little),
    layers: [
      for (final l in all)
        if (l.role != LayerRole.outline) l,
    ],
    outline: outlines.firstOrNull,
    symbol: data.getUint16(6, Endian.little) & 2 == 0
        ? null
        : (
            x: data.getUint16(28, Endian.little),
            y: data.getUint16(30, Endian.little),
          ),
  );
}
