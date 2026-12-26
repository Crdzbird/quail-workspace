import 'dart:typed_data';

import 'package:quail/src/analyzer/style_envelope_debug.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/plain_geometry.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/core_buffer.dart';
import 'package:quail/src/core/quail.dart';
import 'package:quail/src/core/quail_backend.dart';
import 'package:quail/src/core/run_off.dart';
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
  /// core rejects the style. On the web without the core (ADR 0023) a style
  /// of plain square modules is drawn in Dart and any other style, or a
  /// logo, throws a `CoreUnavailableException`.
  QrGeometry geometry(QrCode code, {Uint8List? hidden}) {
    if (Quail.backend == QuailBackend.dartFallback &&
        isPlainStyle(style) &&
        (hidden == null || hidden.isEmpty)) {
      return plainGeometry(code, style.quietZone);
    }
    return _build(code, hidden);
  }

  QrGeometry _build(QrCode code, Uint8List? hidden) => withCore((arena) {
    assert(debugCheckStyle(style), 'reports styles outside the safe envelope');
    final mask = hidden ?? Uint8List(0);
    final options = writeStyle(arena, style)
      ..setPointer('hidden', arena.bytes(mask))
      ..setI32('hidden_length', mask.length);
    final out = arena.slot();
    final status = arena.calls.geometryBuild(
      code.version,
      arena.bytes(code.modules),
      code.modules.length,
      options.address,
      out,
    );
    checkStatus(status, 'geometry');
    return readGeometry(takeBuffer(arena.calls, arena.memory.getPointer(out)));
  });

  /// Builds the geometry of [code] on a short-lived isolate (inline on the
  /// web, which has no isolates).
  Future<QrGeometry> geometryInBackground(QrCode code, {Uint8List? hidden}) =>
      runOff(() => geometry(code, hidden: hidden));
}
