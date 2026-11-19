import 'package:quail_gallery/src/spike/fixture_raster.dart';
import 'package:quail_gallery/src/spike/spike_report.dart';
import 'package:quail_web/quail_web.dart';

/// Runs the M0 spike through the WASM build on the fixture rows in
/// [fixture]. Runs on the main thread; the Worker path comes in M10.
Future<SpikeReport> runSpike(String fixture) async {
  final wasm = await QuailWasm.load();
  final raster = rasterFixture(fixture);
  final result = wasm.spikeDecodeGray8(
    raster.pixels,
    raster.width,
    raster.height,
  );
  return (
    abiVersion: wasm.abiVersion,
    hasReader: wasm.hasReader,
    decoded: result.text ?? 'status ${result.status}',
  );
}
