import 'package:quail/src/grading/module_samples.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_point.dart';

/// Brightness, 0 to 1, of every module centre of an `n` by `n` symbol in a
/// photo, row-major, and of a ring of quiet zone just outside it, with the
/// light and dark levels (the 95th percentile of both and the 5th of the
/// modules).
typedef PhotoGrid = ({
  List<double> modules,
  List<double> quiet,
  double light,
  double dark,
});

double _at(List<double> sorted, double share) =>
    sorted[(share * (sorted.length - 1)).round()];

/// Samples the [n] module symbol whose corners in [photo] are [corners]
/// (top left, top right, bottom right, bottom left, as read) with
/// [moduleSamples] (ADR 0062), and adds its light and dark levels.
PhotoGrid samplePhotoGrid(FrameView photo, List<QrPoint> corners, int n) {
  final (:modules, :quiet, xPitch: _, yPitch: _) = moduleSamples(
    photo,
    corners,
    n,
  );
  return (
    modules: modules,
    quiet: quiet,
    light: _at([...modules, ...quiet]..sort(), 0.95),
    dark: _at([...modules]..sort(), 0.05),
  );
}

/// Whether each module of [grid] reads dark: below halfway between its
/// light and dark levels.
List<bool> darkModules(PhotoGrid grid) {
  final threshold = (grid.light + grid.dark) / 2;
  return [for (final m in grid.modules) m < threshold];
}
