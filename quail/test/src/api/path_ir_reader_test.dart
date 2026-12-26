import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final ir = const QrRenderer().geometry(const QrEncoder().encode('ir')).ir;

  Uint8List copy() => Uint8List.fromList(ir);

  void setU32(Uint8List b, int at, int v) =>
      ByteData.sublistView(b).setUint32(at, v, Endian.little);

  test('reads its own path IR', () {
    final geometry = readGeometry(copy());
    expect(geometry.layers, isNotEmpty);
  });

  test('reads a buffer that starts at an unaligned offset', () {
    final padded = Uint8List(ir.length + 4)..setAll(2, ir);
    final view = Uint8List.sublistView(padded, 2, ir.length + 2);
    expect(
      readGeometry(view).layers,
      hasLength(readGeometry(copy()).layers.length),
    );
  });

  test('keeps the outline apart and rejects a second one', () {
    final shaped = const QrRenderer(
      style: QrStyle(silhouette: QrSilhouette.circle),
    ).geometry(const QrEncoder().encode('ir')).ir;
    expect(readGeometry(shaped).outline, isNotNull);
    final twice = Uint8List.fromList(shaped)..[32] = LayerRole.outline.index;
    expect(() => readGeometry(twice), throwsFormatException);
  });

  test('rejects malformed buffers with FormatException', () {
    final cases = <Uint8List>[
      Uint8List(10),
      copy()..[0] = 0x58,
      copy()..[4] = 2,
      copy()..[32] = 9,
      copy()..[34] = 4,
      (copy()..[20] = 9),
    ];
    final verbs = copy();
    final verbsAt = ByteData.sublistView(verbs).getUint32(52, Endian.little);
    verbs[verbsAt] = 9;
    cases.add(verbs);
    final range = copy();
    setU32(range, 56, ir.length);
    cases.add(range);
    final count = copy();
    setU32(count, 44, 1);
    cases.add(count);
    for (final bytes in cases) {
      expect(() => readGeometry(bytes), throwsFormatException);
    }
  });
}
