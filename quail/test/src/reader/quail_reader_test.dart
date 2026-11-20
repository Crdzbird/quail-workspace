import 'dart:async';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'reader_support.dart';

Future<void> main() async {
  await useCore();

  test('decodes in a worker isolate, or a Web Worker in a browser', () async {
    final reader = await QuailReader.spawn();
    expect(
      reader.backend,
      const bool.fromEnvironment('dart.library.js_interop')
          ? QrReaderBackend.worker
          : QrReaderBackend.isolate,
    );
    await reader.close();
  });
  late QuailReader reader;

  setUp(() async => reader = await QuailReader.spawn());
  tearDown(() async => await reader.close());

  test('decodes on the worker isolate', () async {
    final scan = await reader.decode(renderFrame('worker', frameId: 3));
    expect(scan.frameId, 3);
    expect(scan.results.single.text, 'worker');
    final image = await reader.decodeImage(
      Uint8List(4),
      (bytes) async => renderFrame('codec ${bytes.length}'),
    );
    expect(image.results.single.text, 'codec 4');
  });

  test('worker errors reach the caller as exceptions', () async {
    final bad = FrameView(pixels: Uint8List(4), width: 50, height: 50);
    await expectLater(reader.decode(bad), throwsA(isA<QuailException>()));
    expect((await reader.decode(renderFrame('after'))).results, hasLength(1));
  });

  test('scan keeps the latest frame and counts the dropped ones', () async {
    final frames = [
      for (var i = 0; i < 30; i++) renderFrame('f$i', frameId: i),
    ];
    final results = await reader.scan(Stream.fromIterable(frames)).toList();
    final dropped = results.fold(0, (sum, r) => sum + r.dropped);
    expect(results.length + dropped, 30);
    expect(results.first.frameId, 0);
    expect(results.last.frameId, 29);
    expect(results.last.results.single.text, 'f29');
  });

  test('cancelling a scan stops reading frames', () async {
    final source = StreamController<FrameView>();
    final first = Completer<void>();
    final sub = reader
        .scan(source.stream)
        .listen((_) => first.isCompleted ? null : first.complete());
    source.add(renderFrame('one'));
    await first.future;
    await sub.cancel();
    expect(source.hasListener, isFalse);
    await source.close();
  });

  test('options change at runtime and close rejects new work', () async {
    reader.configure(QrReadPipeline.stillImage);
    final scan = await reader.decode(renderFrame('still'));
    expect(scan.passes, 1);
    final blank = await reader.decode(
      FrameView(
        pixels: Uint8List(400)..fillRange(0, 400, 255),
        width: 20,
        height: 20,
      ),
    );
    expect(blank.passes, 3);
    await reader.close();
    expect(reader.isClosed, isTrue);
    await reader.close();
    await expectLater(reader.decode(renderFrame('late')), throwsStateError);
  });
}
