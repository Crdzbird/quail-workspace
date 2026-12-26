import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';
import 'package:quail_gallery/src/features/restore_demo.dart';
import 'package:quail_gallery/src/features/restore_photo.dart';

Widget _panel(String caption, FrameView frame) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    CustomPaint(
      size: const Size.square(180),
      painter: GrayPainter(frame, step: 2),
    ),
    const SizedBox(height: 4),
    Text(caption),
  ],
);

/// State of [RestoreDemo].
final class RestoreDemoState extends State<RestoreDemo> {
  final QrCode _original = restoreOriginal();
  late final FrameView _photo = restorePhoto(_original);
  QrRestoration? _restored;
  bool _tried = false;

  void _restore() => setState(() {
    _restored = restoreCode(_photo);
    _tried = true;
  });

  String _verdict(QrRestoration r) =>
      'Rebuilt version ${r.code.version}, level ${r.code.ecc.name}, mask '
      '${r.code.mask} from ${r.tried} encodings; ${r.damaged.length} '
      'modules of the photo differed. Identical to the original, module '
      'for module: ${r.code == _original ? 'yes' : 'no'}.';

  @override
  Widget build(BuildContext context) {
    final restored = _restored;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 24,
          runSpacing: 16,
          children: [
            _panel('the damaged photo', _photo),
            if (restored != null)
              _panel('the clean replacement', cleanFrame(restored.code)),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _restore,
          child: const Text('Restore a clean code'),
        ),
        if (restored != null) Text(_verdict(restored)),
        if (_tried && restored == null) const Text('The photo did not read.'),
      ],
    );
  }
}
