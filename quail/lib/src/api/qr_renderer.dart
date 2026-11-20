import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/analyzer/style_envelope_debug.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/native/geometry_native.dart';
import 'package:quail/src/native/geometry_options_struct.dart';
import 'package:quail/src/native/native_buffer.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Turns a [QrCode] into styled vector geometry with the C++ core.
final class QrRenderer {
  /// Creates a renderer for [style].
  const factory({QrStyle style}) = QrRenderer._;

  const new _({this.style = const QrStyle()});

  /// The style applied to every code.
  final QrStyle style;

  /// Builds the geometry of [code] on the calling isolate. [hidden] is an
  /// excavation mask from `solveLogo` (one byte per module), or null.
  ///
  /// The core's buffer is copied once into Dart memory and freed, so the
  /// geometry can move between isolates. Throws a `QuailException` when the
  /// core rejects the style.
  QrGeometry geometry(QrCode code, {Uint8List? hidden}) => using((arena) {
    ensureAbi();
    assert(debugCheckStyle(style), 'reports styles outside the safe envelope');
    final options = arena<GeometryOptionsStruct>();
    writeStyle(options, style, arena);
    final mask = hidden ?? Uint8List(0);
    final maskPtr = arena<Uint8>(mask.length + 1);
    maskPtr.asTypedList(mask.length).setAll(0, mask);
    options.ref
      ..hidden = maskPtr
      ..hiddenLength = mask.length;
    final out = arena<Pointer<Void>>();
    final status = qrGeometryBuild(
      code.version,
      code.modules.address,
      code.modules.length,
      options,
      out,
    );
    checkStatus(status, 'geometry');
    return readGeometry(copyBuffer(out.value));
  });

  /// Builds the geometry of [code] on a short-lived isolate.
  Future<QrGeometry> geometryInIsolate(QrCode code, {Uint8List? hidden}) =>
      Isolate.run(() => geometry(code, hidden: hidden));
}
