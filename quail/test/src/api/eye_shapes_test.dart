import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _text = 'https://example.com/eyes';

QrStyle _eyes(EyeShape frame, EyeShape ball) => QrStyle(
  finderFrame: EyeStyle(shape: frame),
  finderBall: EyeStyle(shape: ball),
  alignmentFrame: EyeStyle(shape: frame),
  alignmentBall: EyeStyle(shape: ball),
);

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode(_text);

  test('the new eye shapes draw finders that read back', () {
    for (final (frame, ball) in const [
      (EyeShape.squircle, EyeShape.squircle),
      (EyeShape.square, EyeShape.flower),
      (EyeShape.square, EyeShape.petals),
      (EyeShape.dotted, EyeShape.circle),
    ]) {
      final g = QrRenderer(style: _eyes(frame, ball)).geometry(code);
      expect(
        const QrVerifier().verifyText(g, _text).matches,
        isTrue,
        reason: '${frame.name} / ${ball.name}',
      );
    }
  });

  test('ball-only shapes as frames and dotted balls are refused', () {
    for (final style in [
      _eyes(EyeShape.flower, EyeShape.square),
      _eyes(EyeShape.petals, EyeShape.square),
      _eyes(EyeShape.square, EyeShape.dotted),
    ]) {
      expect(
        () => QrRenderer(style: style).geometry(code),
        throwsA(isA<QuailException>()),
      );
    }
  });

  test('squircle eyes are inside the envelope, flower and dotted are not', () {
    const envelope = QrSafeEnvelope();
    expect(
      envelope.check(_eyes(EyeShape.squircle, EyeShape.squircle)),
      isEmpty,
    );
    expect(envelope.check(_eyes(EyeShape.square, EyeShape.squircle)), isEmpty);
    expect(envelope.check(_eyes(EyeShape.square, EyeShape.flower)), [
      QrEnvelopeViolation.finderShape,
      QrEnvelopeViolation.alignmentShape,
    ]);
    expect(envelope.check(_eyes(EyeShape.dotted, EyeShape.circle)), [
      QrEnvelopeViolation.finderShape,
      QrEnvelopeViolation.alignmentShape,
    ]);
  });

  test('a leaf rounds the two corners on the diagonal', () {
    const leaf = CornerRadii.leaf(2.5);
    expect(leaf.values, [2.5, 0, 2.5, 0]);
  });

  test('random looks never put a shape where it cannot go', () {
    const anything = QrRandomOptions(safety: QrRandomSafety.anything);
    for (var s = 0; s < 200; s++) {
      final style = const QrRandomizer(options: anything)
          .look('eyes $s', seed: s)
          .style;
      expect(style.finderFrame.shape, isNot(EyeShape.flower));
      expect(style.finderFrame.shape, isNot(EyeShape.petals));
      expect(style.finderFrame.shape, isNot(EyeShape.diamond));
      expect(style.finderBall.shape, isNot(EyeShape.dotted));
    }
  });
}
