import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/qr_read_options.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_rect.dart';
import 'package:quail/src/reader/qr_selection.dart';
import 'package:quail/src/reader/select_results.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'reader_support.dart';

const _many = QrReadPipeline([QrReadOptions(maxSymbols: 16)]);

Future<void> main() async {
  await useCore();
  test('finds 1 to 16 codes in one frame', () {
    for (final count in [1, 2, 5, 9, 16]) {
      final frame = canvasFrame(
        4 * 100,
        4 * 100,
        [for (var i = 0; i < count; i++) 'code $i'],
        [for (var i = 0; i < count; i++) ((i % 4) * 100, (i ~/ 4) * 100)],
      );
      final texts = decodeFrame(
        frame,
        pipeline: _many,
      ).results.map((r) => r.text);
      expect(texts.toSet(), {for (var i = 0; i < count; i++) 'code $i'});
    }
  });

  test('selection policies pick by order, centre, size and window', () {
    final frame = canvasFrame(
      400,
      300,
      ['corner', 'centre', 'big'],
      [(5, 5), (160, 110), (250, 150)],
    );
    final all = decodeFrame(frame, pipeline: _many).results;
    expect(all, hasLength(3));
    List<String?> pick(QrSelection s) => [
      for (final r in selectResults(all, s, size: (width: 400, height: 300)))
        r.text,
    ];
    expect(pick(QrSelection.all), hasLength(3));
    expect(pick(QrSelection.first), hasLength(1));
    expect(pick(QrSelection.nearestToCenter), ['centre']);
    expect(pick(const QrSelection.inside(QrRect(0, 0, 120, 120))), ['corner']);
    expect(pick(const QrSelection.inside(QrRect(390, 290, 5, 5))), isEmpty);
    expect(
      selectResults([], QrSelection.largest, size: (width: 1, height: 1)),
      isEmpty,
    );
    final big = canvasFrame(400, 300, ['small', 'big'], [(5, 5), (150, 60)]);
    final both = decodeFrame(big, pipeline: _many).results;
    final sized = [
      ...both.where((r) => r.text == 'small'),
      ...both.where((r) => r.text == 'big'),
    ];
    expect(resultArea(sized.first), greaterThan(0));
    expect(
      selectResults(
        sized,
        QrSelection.largest,
        size: (width: 400, height: 300),
      ),
      [sized.reduce((a, b) => resultArea(a) >= resultArea(b) ? a : b)],
    );
    expect(const QrRect(1, 2, 3, 4), const QrRect(1, 2, 3, 4));
    expect(
      const QrRect(1, 2, 3, 4).hashCode,
      const QrRect(1, 2, 3, 4).hashCode,
    );
    expect(const QrRect(1, 2, 3, 4).toString(), 'QrRect(1, 2, 3, 4)');
  });
}
