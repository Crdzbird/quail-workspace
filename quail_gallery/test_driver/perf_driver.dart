import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

/// Writes one timeline summary per traced case to `build/`.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    for (final MapEntry(:key, :value) in (data ?? const {}).entries) {
      final timeline = driver.Timeline.fromJson(value as Map<String, dynamic>);
      await driver.TimelineSummary.summarize(timeline)
          .writeTimelineToFile(key, pretty: true);
    }
  },
);
