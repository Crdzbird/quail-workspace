import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/screen/quail_screen_code.dart';
import 'package:quail_flutter/src/screen/screen_code_painter.dart';

/// State of [QuailScreenCode]: a ticker that swaps the frames on every
/// display refresh that came soon enough.
final class QuailScreenCodeState extends State<QuailScreenCode>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  int _phase = 0;

  void _tick(Duration elapsed) {
    final gap = (elapsed - _last).inMicroseconds;
    _last = elapsed;
    final soon = gap > 0 && gap <= 1000000 / widget.minRefreshRate;
    setState(() => _phase = soon ? (_phase == 1 ? 2 : 1) : 0);
  }

  void _sync() {
    if (widget.flickering && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
      return;
    }
    if (!widget.flickering && _ticker.isActive) {
      _ticker.stop();
      _phase = 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(QuailScreenCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (first, second) = screenLevels(widget.level, widget.delta);
    final dark = switch (_phase) {
      1 => first,
      2 => second,
      _ => widget.level,
    };
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: ScreenCodePainter(
          code: widget.code,
          ground: widget.level,
          dark: dark,
          quietZone: widget.quietZone,
        ),
      ),
    );
  }
}
