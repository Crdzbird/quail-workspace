import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';
import 'package:quail_gallery/src/showcase/motion_page.dart';

const _effects = <String, QrModuleEffect>{
  'fade': QrModuleEffect.fade,
  'scale': QrModuleEffect.scale,
  'ripple': QrModuleEffect.ripple,
  'wave': QrModuleEffect.wave,
  'typewriter': QrModuleEffect.typewriter,
};

const _breathing = QrModuleEffect(
  order: QrEffectOrder.radial,
  look: QrEffectLook.scale,
  spread: 0.5,
  floor: QrEffectScannability.scannableFloor,
);

const _shapes = [
  ModuleStyle(),
  ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  ModuleStyle(shape: ModuleShape.rounded, radius: 0.35),
  ModuleStyle(shape: ModuleShape.diamond),
];

const _colors = [Color(0xFF000000), Color(0xFF6A1B9A), Color(0xFF00695C)];

/// State of [MotionPage]: one repeating controller and the morph inputs.
final class MotionPageState extends State<MotionPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  /// The endless repeat of the reveal loop; it completes only on dispose.
  late final TickerFuture running = _loop.repeat(reverse: true);

  int _step = 0;

  QuailCode _reveal(QrModuleEffect effect) => QuailCode(
    data: 'https://example.com/quail/motion',
    motion: QuailMotion(effect: effect, driver: _loop, pauseOnTouch: true),
  );

  @override
  void initState() {
    super.initState();
    running.orCancel.ignore();
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    return codeGrid([
      for (final MapEntry(key: name, value: effect) in _effects.entries)
        labelledCode('$name (hold to settle)', _reveal(effect)),
      labelledCode(
        'breathing, floor ${QrEffectScannability.scannableFloor}',
        _reveal(_breathing),
      ),
      labelledCode(
        'morph: tap to change',
        QuailCode(
          data: 'https://example.com/quail/morph/$step',
          style: QrStyle(data: _shapes[step % _shapes.length]),
          brushes: QuailBrushes(
            foreground: SolidBrush(_colors[step % _colors.length]),
          ),
          motion: const QuailMotion(
            effect: QrModuleEffect.ripple,
            duration: Duration(milliseconds: 900),
          ),
        ),
      ),
      FilledButton(
        onPressed: () => setState(() => _step++),
        child: const Text('Next morph'),
      ),
    ]);
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }
}
