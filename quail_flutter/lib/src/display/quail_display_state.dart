import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/display/quail_display.dart';

const TextStyle _text = TextStyle(color: Color(0xFF1B1F24), fontSize: 18);

/// State of [QuailDisplay]: raises the brightness while mounted.
final class QuailDisplayState extends State<QuailDisplay> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.brightness?.raise());
  }

  @override
  void dispose() {
    unawaited(widget.brightness?.restore());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: widget.surface,
    child: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final side = math.min(box.maxWidth, box.maxHeight) * 0.8;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.title case final t?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(t, style: _text, textAlign: TextAlign.center),
                  ),
                SizedBox.square(dimension: side, child: widget.code),
                if (widget.caption case final c?)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(c, style: _text, textAlign: TextAlign.center),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
