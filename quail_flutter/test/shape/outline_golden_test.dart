@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import '../helpers/capture.dart';

const _data = 'https://example.com/outlines';

final Map<String, QrStyle> _outlines = {
  'circle': const QrStyle(silhouette: QrSilhouette.circle),
  'rounded_square': QrStyle(silhouette: QrSilhouette.roundedSquare(0.6)),
  'squircle': QrStyle(silhouette: QrSilhouette.squircle()),
  'hexagon': QrStyle(silhouette: QrSilhouette.polygon(6)),
  'heart': QrStyle(
    silhouette: QrSilhouette.heart,
    data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  ),
  'star': QrStyle(silhouette: QrSilhouette.star),
  'circle_quiet_zone': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.quietZone,
  ),
  'shield': QrStyle(silhouette: QrSilhouette.shield),
  'speech_bubble': QrStyle(silhouette: QrSilhouette.speechBubble),
  'circle_padding': const QrStyle(
    silhouette: QrSilhouette.circle,
    outerPadding: 3,
  ),
};

void main() {
  for (final MapEntry(key: name, value: style) in _outlines.entries) {
    testWidgets('outline golden $name', (tester) async {
      await tester.pumpWidget(
        frame(
          ColoredBox(
            color: const Color(0xFF263238),
            child: QuailCode(
              data: _data,
              style: style,
              background: const QuailBackground(
                brush: RadialGradientBrush(
                  colors: [Color(0xFFFFFFFF), Color(0xFFE0F2F1)],
                ),
              ),
            ),
          ),
          size: 320,
        ),
      );
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('goldens/outline_$name.png'),
      );
    });
  }
}
