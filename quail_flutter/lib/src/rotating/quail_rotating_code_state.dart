import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/motion/quail_motion.dart';
import 'package:quail_flutter/src/rotating/quail_rotating_code.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// State of [QuailRotatingCode]: one timer, set for the next window.
final class QuailRotatingCodeState extends State<QuailRotatingCode> {
  Timer? _timer;
  String? _data;

  @override
  void initState() {
    super.initState();
    unawaited(_tick());
  }

  Future<void> _tick() async {
    final now = widget.clock();
    final ms = widget.period.inMilliseconds;
    _timer = Timer(
      Duration(milliseconds: ms - now.millisecondsSinceEpoch % ms),
      () => unawaited(_tick()),
    );
    final data = await widget.payloadAt(now);
    if (mounted) {
      setState(() => _data = data);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (_data) {
    final d? =>
      widget.builder?.call(d) ??
          QuailCode(data: d, motion: const QuailMotion()),
    null => const SizedBox.shrink(),
  };
}
