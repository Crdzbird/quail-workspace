import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/png_button.dart';

/// State of [PngButton]: the result line.
final class PngButtonState extends State<PngButton> {
  String _result = 'Not rendered yet';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FilledButton(
        onPressed: () => startRender(
          widget.code,
          (r) => mounted ? setState(() => _result = r) : null,
        ),
        child: const Text('Render PNG for sharing'),
      ),
      const SizedBox(height: 8),
      Text(_result),
    ],
  );
}
