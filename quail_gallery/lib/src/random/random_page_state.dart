import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/random/pin_menu.dart';
import 'package:quail_gallery/src/random/random_controls.dart';
import 'package:quail_gallery/src/random/random_page.dart';
import 'package:quail_gallery/src/random/random_pins.dart';

/// State of [RandomPage]: the seed, the logo switch and the pins.
final class RandomPageState extends State<RandomPage> {
  int _seed = 0;
  bool _logo = false;
  QrRandomSafety _safety = QrRandomSafety.scannable;
  ModuleShape? _shape;
  EyeShape? _frame;
  DecorationPattern? _decoration;
  String? _outline;
  QrFillMode? _mode;
  QrPatternStyle? _pattern;

  RandomPins get _pins => (
    safety: _safety,
    shape: _shape,
    frame: _frame,
    outline: _outline,
    decoration: _decoration,
    mode: _mode,
    pattern: _pattern,
  );

  @override
  Widget build(BuildContext context) {
    final look = randomData.randomLook(
      seed: _seed,
      options: optionsOf(_pins),
      logo: _logo,
    );
    final code = look.toQuailCode(randomData, logo: _logo ? randomLogo : null);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        children: [
          lookPanel(look, code),
          randomControls(
            onReroll: () => setState(() => _seed = look.seed + 1),
            logo: _logo,
            onLogo: (v) => setState(() => _logo = v),
            snippet: snippetOf(randomData, look.seed, _pins, logo: _logo),
            pins: [
              pinMenu(
                'safety',
                QrRandomSafety.values,
                _safety,
                (v) => setState(() => _safety = v ?? QrRandomSafety.scannable),
              ),
              pinMenu(
                'modules',
                ModuleShape.values,
                _shape,
                (v) => setState(() => _shape = v),
              ),
              pinMenu(
                'finder frame',
                EyeShape.values,
                _frame,
                (v) => setState(() => _frame = v),
              ),
              outlineMenu(
                pinOutlines.keys.toList(),
                _outline,
                (v) => setState(() => _outline = v),
              ),
              pinMenu(
                'decoration',
                DecorationPattern.values,
                _decoration,
                (v) => setState(() => _decoration = v),
              ),
              pinMenu(
                'colours',
                QrFillMode.values,
                _mode,
                (v) => setState(() => _mode = v),
              ),
              pinMenu(
                'pattern',
                QrPatternStyle.values,
                _pattern,
                (v) => setState(() => _pattern = v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
