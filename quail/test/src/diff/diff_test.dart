import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../restore/damaged_photo.dart';

const List<({int x, int y})> _edits = [
  (x: 12, y: 14),
  (x: 20, y: 11),
  (x: 15, y: 22),
  (x: 25, y: 18),
  (x: 18, y: 27),
  (x: 28, y: 30),
];

QrCode _menu(String text, {int mask = 2}) =>
    QrEncoder(options: EncodeOptions(minVersion: 4, maxVersion: 4, mask: mask))
        .encode(text);

QrCode _edited(QrCode code, List<({int x, int y})> edits) {
  final modules = Uint8List.fromList(code.modules);
  for (final e in edits) {
    modules[e.y * code.size + e.x] ^= 1;
  }
  return QrCode(
    version: code.version,
    ecc: code.ecc,
    mask: code.mask,
    modules: modules,
  );
}

void main() {
  setUpAll(useCore);
  late final v1 = _menu('https://example.com/menu/v1');

  test('a diff finds exactly the edited modules', () {
    expect(QrCodeDiff.of(v1, v1).changed, isEmpty);
    final diff = QrCodeDiff.of(v1, _edited(v1, _edits));
    expect(diff.changed, _edits.toList()..sort((a, b) => a.y - b.y));
    expect(diff.resized, isFalse);
    expect(diff.share, closeTo(6 / (33 * 33), 1e-9));
    final parts = diff.changedParts;
    expect(parts.values.reduce((a, b) => a + b), 6);
    final small = const QrEncoder().encode('v1');
    final grown = QrCodeDiff.of(small, v1);
    expect(grown.resized, isTrue);
    expect(grown.changed, hasLength(33 * 33));
    expect(grown.changedParts, isEmpty);
  });

  test('a new menu changes data, a new mask also the format', () {
    final v2 = _menu('https://example.com/menu/v2');
    final same = QrCodeDiff.of(v1, v2).changedParts;
    expect(same[QrXrayPart.format], isNull);
    expect(same[QrXrayPart.finder], isNull);
    expect(
      (same[QrXrayPart.data] ?? 0) + (same[QrXrayPart.errorCorrection] ?? 0),
      greaterThan(0),
    );
    final masked = QrCodeDiff.of(
      v1,
      _menu('https://example.com/menu/v2', mask: 5),
    );
    expect(masked.changedParts[QrXrayPart.format], greaterThan(0));
  });

  test('a proof check lists the misprinted modules from a photo', () {
    final clean = checkProof(damagedPhoto(v1, 1, blots: 0), v1);
    expect(clean.readable, isTrue);
    expect(clean.text, 'https://example.com/menu/v1');
    expect(clean.passes, isTrue);
    for (final seed in [1, 2, 3]) {
      final misprint = _edited(v1, _edits);
      final check = checkProof(damagedPhoto(misprint, seed, blots: 0), v1);
      expect(check.text, 'https://example.com/menu/v1');
      expect(check.mismatches.toSet(), _edits.toSet(), reason: '$seed');
      expect(check.passes, isFalse);
    }
  });

  test('a wrong proof shows the diff, a blank one does not read', () {
    final wrong = _menu('https://example.com/menu/v2');
    final check = checkProof(damagedPhoto(wrong, 4, blots: 0), v1);
    expect(check.text, 'https://example.com/menu/v2');
    final changed = QrCodeDiff.of(v1, wrong).changed;
    expect(changed.length, greaterThan(20));
    expect(check.mismatches, changed);
    final blank = FrameView(pixels: Uint8List(64 * 64), width: 64, height: 64);
    final none = checkProof(blank, v1);
    expect(none.readable, isFalse);
    expect(none.mismatches, isEmpty);
    expect(none.passes, isFalse);
  });
}
