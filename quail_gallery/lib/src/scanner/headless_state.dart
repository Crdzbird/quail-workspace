import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/scanner/headless_view.dart';
import 'package:quail_gallery/src/scanner/state_name.dart';

/// State of [HeadlessView]: listens to the controller's outputs.
final class HeadlessState extends State<HeadlessView> {
  StreamSubscription<ScanEvent>? _events;
  Future<void>? _started;

  @override
  void initState() {
    super.initState();
    final c = widget.controller..setWindow(null);
    _events = c.events.listen(
      (e) => e is CodeAppeared ? widget.onDetect(e.code) : null,
    );
    _started = c.start();
  }

  @override
  void dispose() {
    unawaited(_events?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    const style = TextStyle(
      color: Colors.white,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return FutureBuilder<void>(
      future: _started,
      builder: (context, _) => ListenableBuilder(
        listenable: Listenable.merge([c.state, c.frame, c.hints]),
        builder: (context, _) {
          final f = c.frame.value;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'state: ${stateName(c.state.value)}\n'
              'frame: ${f?.width}x${f?.height}, id ${f?.frameId}\n'
              'decode: ${f?.elapsed.inMicroseconds} us, '
              'dropped ${f?.dropped}, passes ${f?.passes}\n'
              'hints: ${c.hints.value.map((h) => h.name).join(', ')}\n'
              'codes: ${f?.results.map((r) => r.text).join(' | ')}',
              style: style,
            ),
          );
        },
      ),
    );
  }
}
