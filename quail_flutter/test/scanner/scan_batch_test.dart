import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import 'scanner_support.dart';

const _geometry = PreviewGeometry(imageWidth: 320, imageHeight: 240);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a batch collects confirmed codes once each', () async {
    final source = FakeFrameSource(_geometry);
    final c = ScannerController(source: source)
      ..setPipeline(QrReadPipeline.balanced)
      ..setPolicy(const QrScanPolicy(lostAfter: 1));
    final fresh = <String>[];
    final batch = ScanBatch(c, onNew: (e) => fresh.add(e.text));
    var changes = 0;
    batch.addListener(() => changes++);
    await c.start();
    for (final text in ['A-1', 'B-2']) {
      await feed(
        source.push,
        codeFrame(text),
        c.events.firstWhere((e) => e is CodeAppeared),
      );
    }
    expect(fresh, ['A-1', 'B-2']);
    expect(batch.batch.entries.map((e) => e.text), ['A-1', 'B-2']);
    expect(changes, 2);
    batch.remove(batch.batch.entries.first.key);
    expect(batch.batch.length, 1);
    batch.clear();
    expect(batch.batch.length, 0);
    expect(changes, 4);
    batch.dispose();
    await c.dispose();
  });
}
