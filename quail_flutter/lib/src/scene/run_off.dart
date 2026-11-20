import 'dart:isolate';

import 'package:flutter/foundation.dart';

/// Runs [work] on a short-lived isolate, or inline on the web, which has no
/// isolates (ADR 0023).
Future<T> runOff<T>(T Function() work) =>
    kIsWeb ? Future(work) : Isolate.run(work);
