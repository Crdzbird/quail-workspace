import 'dart:ffi';

import 'package:quail/src/native/check_struct.dart';

/// Number of checks the core analyzer reports.
const int coreCheckCount = 7;

/// Mirror of the C `qr_analysis` struct.
final class AnalysisStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// 0 to 100.
  @Int32()
  external int score;

  /// 0 ok, 1 risky, 2 failing.
  @Int32()
  external int verdict;

  /// Risk flag bits.
  @Uint32()
  external int flags;

  /// Data modules whose centre reads the wrong colour.
  @Int32()
  external int wrongModules;

  /// Data modules hidden by the excavation mask.
  @Int32()
  external int hiddenModules;

  /// The checks in `qr_check_count` order.
  @Array(coreCheckCount)
  external Array<CheckStruct> checks;
}
