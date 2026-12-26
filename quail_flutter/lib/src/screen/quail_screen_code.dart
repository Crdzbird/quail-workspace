import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/screen/quail_screen_code_state.dart';

/// An invisible screen code (ADR 0086): while [flickering], the dark
/// modules of [code] alternate every display refresh between the two
/// `screenLevels` of the grey [level] and [delta], so people see flat
/// grey and a camera with a short exposure sees the code. Simulated only:
/// it may flicker visibly on real screens. To stay within safe limits it
/// alternates only while frames come at least [minRefreshRate] a second,
/// showing the steady grey on slower displays and dropped frames, and
/// `screenLevels` refuses a swing of `maxScreenSwing` or more.
final class QuailScreenCode extends StatefulWidget {
  /// Shows [code].
  const factory({
    required QrCode code,
    int level,
    int delta,
    bool flickering,
    double minRefreshRate,
    int quietZone,
    Key? key,
  }) = QuailScreenCode._;

  const new _({
    required this.code,
    this.level = 128,
    this.delta = 8,
    this.flickering = false,
    this.minRefreshRate = 80,
    this.quietZone = 4,
    super.key,
  });

  /// The code to hide.
  final QrCode code;

  /// The grey people see, 0 to 255.
  final int level;

  /// How many grey levels the first frame lifts the dark modules.
  final int delta;

  /// Whether the frames alternate; the steady grey shows when not.
  final bool flickering;

  /// The slowest display, in frames a second, that may flicker.
  final double minRefreshRate;

  /// Grey margin in modules.
  final int quietZone;

  @override
  State<QuailScreenCode> createState() => QuailScreenCodeState();
}
