import 'package:material_ui/material_ui.dart';
import 'package:quail_extension/src/output_buttons.dart';
import 'package:quail_extension/src/pin_menu.dart';
import 'package:quail_extension/src/popup_options.dart';
import 'package:quail_extension/src/popup_page.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// State of [PopupPage]: the address, the seed and the pins.
final class PopupPageState extends State<PopupPage> {
  late final Future<String> _url = widget.url();
  final GlobalKey _boundary = GlobalKey();
  int _seed = DateTime.now().millisecondsSinceEpoch & 0xFFFFFF;
  bool _scannable = true;
  String? _modules;
  String? _outline;
  String? _colours;
  String _status = '';

  Widget _body(String url) {
    final look = url.randomLook(
      seed: _seed,
      options: popupOptions(
        scannable: _scannable,
        modules: _modules,
        outline: _outline,
        colours: _colours,
      ),
    );
    final names = [for (final v in ModuleShape.values) v.name];
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(url, maxLines: 1, overflow: TextOverflow.ellipsis),
        RepaintBoundary(
          key: _boundary,
          child: SizedBox.square(dimension: 240, child: look.toQuailCode(url)),
        ),
        Text('seed ${look.seed}, ${look.report.verdict.name}'),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: () => setState(() => _seed = look.seed + 1),
              child: const Text('Re-roll'),
            ),
            const Text('scannable'),
            Switch(
              value: _scannable,
              onChanged: (v) => setState(() => _scannable = v),
            ),
          ],
        ),
        pinMenu(
          'modules',
          names,
          _modules,
          (v) => setState(() => _modules = v),
        ),
        pinMenu(
          'outline',
          popupOutlines.keys.toList(),
          _outline,
          (v) => setState(() => _outline = v),
        ),
        pinMenu(
          'colours',
          [for (final v in QrFillMode.values) v.name],
          _colours,
          (v) => setState(() => _colours = v),
        ),
        outputButtons(
          url: url,
          look: look,
          key: _boundary,
          onStatus: (s) => setState(() => _status = s),
        ),
        Text(_status),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: _url,
    builder: (context, snapshot) => switch (snapshot.data) {
      final String url => _body(url),
      null => const Center(child: CircularProgressIndicator()),
    },
  );
}
