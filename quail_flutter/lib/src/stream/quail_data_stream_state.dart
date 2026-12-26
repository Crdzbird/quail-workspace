import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/glyph/quail_symbol.dart';
import 'package:quail_flutter/src/stream/quail_data_stream.dart';

/// State of [QuailDataStream]: one periodic timer and the current code.
final class QuailDataStreamState extends State<QuailDataStream> {
  Timer? _timer;
  int _frame = 0;
  late QrCode _code = _encode();

  QrCode _encode() {
    widget.onFrame?.call(_frame);
    return widget.stream.code(_frame, ecc: widget.ecc);
  }

  void _start() {
    _timer?.cancel();
    final micros = (1000000 / widget.framesPerSecond).round();
    _timer = Timer.periodic(Duration(microseconds: micros), (_) {
      _frame++;
      setState(() => _code = _encode());
    });
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(QuailDataStream oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stream != widget.stream || oldWidget.ecc != widget.ecc) {
      _frame = 0;
      _code = _encode();
    }
    if (oldWidget.framesPerSecond != widget.framesPerSecond) {
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => QuailSymbol(
    code: _code,
    foreground: widget.foreground,
    background: widget.background,
  );
}
