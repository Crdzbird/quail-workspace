import 'package:quail/src/core/core.dart';

export 'package:quail/src/core/core.dart' show checkAbi, checkStatus;

/// Throws a [StateError] when the loaded core has another ABI major.
void ensureAbi() => checkedCore();
