import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/doctor_photos.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';

TableRow _row(String name, FrameView photo) {
  final d = diagnoseScan(photo);
  final top = d.top;
  return TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.all(4),
        child: CustomPaint(
          size: const Size.square(64),
          painter: GrayPainter(photo, step: photo.width ~/ 64 + 1),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(4),
        child: Text('$name\n${d.reads ? 'reads' : 'does not read'}'),
      ),
      Padding(
        padding: const EdgeInsets.all(4),
        child: Text(
          top == null
              ? 'Healthy: nothing threatens the read.'
              : '${top.problem.name} (${top.evidence})\n${top.fix}',
        ),
      ),
    ],
  );
}

/// The scan doctor on photos of one code with a fault each: whether a
/// live scanner reads it, the worst finding and its fix.
Widget doctorDemo() => Table(
  columnWidths: const {
    0: IntrinsicColumnWidth(),
    1: IntrinsicColumnWidth(),
    2: FlexColumnWidth(),
  },
  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
  children: [
    for (final MapEntry(:key, :value) in doctorPhotos().entries)
      _row(key, value),
  ],
);
