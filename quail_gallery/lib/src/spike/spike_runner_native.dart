import 'dart:isolate';

import 'package:quail/quail.dart';
import 'package:quail/spike.dart';
import 'package:quail_gallery/src/spike/fixture_raster.dart';
import 'package:quail_gallery/src/spike/spike_report.dart';

/// Runs the M0 spike off the UI isolate on the fixture rows in [fixture].
Future<SpikeReport> runSpike(String fixture) {
  return Isolate.run(() {
    final raster = rasterFixture(fixture);
    final result = spikeDecodeGray8(raster.pixels, raster.width, raster.height);
    return (
      abiVersion: quailAbiVersion(),
      hasReader: quailHasReader(),
      decoded: result.text ?? 'status ${result.status}',
    );
  });
}
