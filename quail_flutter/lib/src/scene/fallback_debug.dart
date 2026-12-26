import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';

bool _reported = false;

/// Prints once that codes are drawn as plain squares because the core is
/// unavailable ([error]). Returns true, so it can run inside an `assert`.
bool debugReportFallback(CoreUnavailableException error) {
  if (!_reported) {
    _reported = true;
    debugPrint(
      'quail: drawing plain square modules without logos, because the core '
      'is unavailable ($error). See ADR 0023.',
    );
  }
  return true;
}
