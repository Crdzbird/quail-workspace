import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/picture/quail_picture_code_state.dart';

/// A code of [data] with [image] drawn into its modules as a halftone
/// (ADR 0064), at level H, checked by quail's reader before it shows.
final class QuailPictureCode extends StatefulWidget {
  /// Creates the code.
  const factory({
    required String data,
    required ImageProvider image,
    QrBrush foreground,
    QrBrush background,
    double cameraBlur,
    Key? key,
  }) = QuailPictureCode._;

  const new _({
    required this.data,
    required this.image,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    this.cameraBlur = 0.15,
    super.key,
  });

  /// The text to encode.
  final String data;

  /// The picture.
  final ImageProvider image;

  /// Brush of dark sub-cells.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  /// Camera blur, in modules, the result must survive.
  final double cameraBlur;

  @override
  State<QuailPictureCode> createState() => QuailPictureCodeState();
}
