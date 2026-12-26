import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/src/reader/qr_content_type.dart';
import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/reader/qr_read_error.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/qr_scan_policy.dart';
import 'package:quail/src/reader/qr_symbol_info.dart';
import 'package:quail/src/reader/scan_event.dart';
import 'package:quail/src/reader/scan_tracker.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

QrReadResult _code(String text, {int dx = 0, bool valid = true}) =>
    QrReadResult(
      text: text,
      textValid: true,
      charsetGuessed: false,
      rawBytes: Uint8List.fromList(utf8.encode(text)),
      eciBytes: Uint8List(0),
      hasEci: false,
      info: const QrSymbolInfo(
        formatName: 'QR Code',
        format: null,
        symbologyId: ']Q1',
        version: 1,
        ecc: null,
        mask: 0,
        unusedEcc: 1,
        orientation: 0,
        mirrored: false,
        inverted: false,
        readerInit: false,
        contentType: QrContentType.text,
      ),
      corners: [
        QrPoint(10 + dx, 10),
        QrPoint(50 + dx, 10),
        QrPoint(50 + dx, 50),
        QrPoint(10 + dx, 50),
      ],
      error: valid ? QrReadError.none : QrReadError.checksum,
      errorMessage: '',
      frameId: 0,
    );

QrScanFrame _frame(List<QrReadResult> results) => QrScanFrame(
  results: results,
  frameId: 0,
  elapsed: Duration.zero,
  passes: 1,
  detected: results.isNotEmpty,
  width: 100,
  height: 100,
);

List<String> _names(List<ScanEvent> events) => [
  for (final e in events.skip(1))
    switch (e) {
      CodeAppeared(:final code) => 'appeared ${code.result.text}',
      CodeUpdated(:final code) => 'updated ${code.result.text}',
      CodeLost(:final code) => 'lost ${code.result.text}',
      FrameScanned() => 'frame',
    },
];

Future<void> main() async {
  await useCore();
  test('confirms after consecutive frames and survives jitter', () {
    var clock = Duration.zero;
    final t = ScanTracker(
      policy: const QrScanPolicy(requireConsecutive: 3, lostAfter: 3),
      now: () => clock,
    );
    final log = <String>[];
    for (final dx in [0, 1, 0, 0, 2]) {
      log.addAll(
        _names(t.add(_frame([_code('a', dx: dx), _code('a', dx: dx)]))),
      );
    }
    expect(log, ['appeared a', 'updated a']);
    expect(_names(t.add(_frame([_code('a', valid: false)]))), isEmpty);
    expect(_names(t.add(_frame([]))), isEmpty);
    expect(_names(t.add(_frame([]))), ['lost a']);
    clock = const Duration(seconds: 1);
    for (var i = 0; i < 3; i++) {
      log
        ..clear()
        ..addAll(_names(t.add(_frame([_code('a')]))));
    }
    expect(log, ['updated a']);
  });
}
