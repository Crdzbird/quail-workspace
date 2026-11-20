import 'dart:async';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'reader_support.dart';

Future<void> main() async {
  await useCore();
  late QuailReader reader;

  setUp(() async => reader = await QuailReader.spawn());
  tearDown(() async => await reader.close());

  test('scan events report appearance once and the loss', () async {
    final frames = [
      for (var i = 0; i < 4; i++) renderFrame('live', frameId: i),
      for (var i = 4; i < 7; i++)
        FrameView(
          pixels: Uint8List(100)..fillRange(0, 100, 255),
          width: 10,
          height: 10,
          frameId: i,
        ),
    ];
    final controller = StreamController<FrameView>();
    final events = scanEvents(
      reader,
      controller.stream,
      policy: const QrScanPolicy(requireConsecutive: 2, lostAfter: 2),
    ).toList();
    for (final f in frames) {
      controller.add(f);
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    await controller.close();
    final kinds = (await events).map((e) => e.runtimeType).toList();
    expect(kinds.where((k) => k == CodeAppeared), hasLength(1));
    expect(kinds.where((k) => k == CodeLost), hasLength(1));
    expect(kinds.where((k) => k == FrameScanned), hasLength(7));
  });
}
