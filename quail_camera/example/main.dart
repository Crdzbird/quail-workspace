import 'package:flutter/widgets.dart';
import 'package:quail_camera/quail_camera.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Scans codes with the back camera and prints what they say. The app needs
/// the camera permission entries of the README.
void main() {
  final controller = ScannerController(source: CameraFrameSource());
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: QuailScanner(
        controller: controller,
        onDetect: (code) => debugPrint(code.result.text),
      ),
    ),
  );
}
