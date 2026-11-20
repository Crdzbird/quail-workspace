import 'package:quail/quail.dart';
import 'package:quail_gallery/src/spike/fixture_raster.dart';
import 'package:quail_gallery/src/spike/spike_report.dart';

/// Runs the M0 spike check through the WASM core on the fixture rows in
/// [fixture], with the reader on the page's thread.
Future<SpikeReport> runSpike(String fixture) async {
  final raster = rasterFixture(fixture);
  final scan = decodeFrame(
    FrameView(
      pixels: raster.pixels,
      width: raster.width,
      height: raster.height,
    ),
  );
  final hit = scan.results.where((r) => r.isValid).firstOrNull;
  return (
    abiVersion: quailAbiVersion(),
    hasReader: quailHasReader(),
    decoded: hit?.text ?? 'nothing decoded',
  );
}
