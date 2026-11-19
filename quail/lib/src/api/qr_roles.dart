import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/api/module_role.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/native/geometry_native.dart';
import 'package:quail/src/native/native_buffer.dart';

/// The role of every module of a symbol version.
final class QrRoles {
  /// Creates roles from the core's packed buffer for [version].
  const factory({required int version, required Uint8List bytes}) = QrRoles._;

  const new _({required this.version, required this.bytes});

  /// The version, 1 to 40.
  final int version;

  /// Packed roles as written by `qr_roles`.
  final Uint8List bytes;

  /// Side length in modules.
  int get size => version * 4 + 17;

  int _i(int x, int y) => y * size + x;

  /// Role of the module at column [x], row [y].
  ModuleRole roleAt(int x, int y) => ModuleRole.values[bytes[4 * _i(x, y)]];

  /// Finder or alignment index of the module, else 0.
  int groupAt(int x, int y) => bytes[4 * _i(x, y) + 1];

  /// Codeword index carried by the module, or -1.
  int codewordAt(int x, int y) =>
      ByteData.sublistView(bytes)
          .getInt16(4 * size * size + 2 * _i(x, y), Endian.little);

  /// Bit within the codeword (7 is the most significant).
  int bitAt(int x, int y) => bytes[4 * _i(x, y) + 2];
}

/// The module roles of a symbol of [version] (1 to 40).
QrRoles moduleRoles(int version) => using((arena) {
  ensureAbi();
  final out = arena<Pointer<Void>>();
  checkStatus(qrRoles(version, out), 'roles');
  return QrRoles(version: version, bytes: copyBuffer(out.value));
});
