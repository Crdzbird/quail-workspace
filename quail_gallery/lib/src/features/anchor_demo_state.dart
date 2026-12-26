import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/anchor_demo.dart';

const Size _code = Size.square(120);

List<Offset> _corners(double t) {
  final turn = sin(2 * pi * t) * 50 * pi / 180;
  final centre = Offset(170 + 50 * sin(2 * pi * t), 110 + 12 * cos(4 * pi * t));
  return [
    for (final (x, y) in [
      (-60.0, -60.0),
      (60.0, -60.0),
      (60.0, 60.0),
      (-60.0, 60.0),
    ])
      centre + Offset(x * cos(turn), y) * (400 / (400 + x * sin(turn))),
  ];
}

/// State of [AnchorDemo]: a looping animation of the code's corners.
final class AnchorDemoState extends State<AnchorDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  Widget _pinned(Matrix4 m, Widget child) => Positioned(
    left: 0,
    top: 0,
    child: Transform(
      transform: m,
      child: SizedBox.fromSize(size: _code, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    if (!still && !_loop.isAnimating) {
      _loop.repeat();
    }
    return SizedBox(
      width: 340,
      height: 220,
      child: ColoredBox(
        color: const Color(0xFF263238),
        child: AnimatedBuilder(
          animation: _loop,
          builder: (context, _) {
            final m = anchorMatrix(_corners(still ? 0.1 : _loop.value), _code);
            return Stack(
              children: [
                _pinned(m, const QuailCode(data: 'https://example.com/menu')),
                _pinned(
                  m,
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(6),
                        child: Text('Pinned', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
