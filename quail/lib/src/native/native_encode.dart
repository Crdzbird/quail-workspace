import 'dart:typed_data';

import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/structs_export.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';

const int _maxModules = 177 * 177;

const Map<int, EncodeErrorCode> _errors = {
  1: EncodeErrorCode.invalidArgument,
  6: EncodeErrorCode.capacityExceeded,
  7: EncodeErrorCode.invalidUtf8,
  8: EncodeErrorCode.emptyPayload,
};

/// Encodes [payload] with the C++ core (UTF-8 text unless [binary]).
///
/// Throws [EncodeException] with the same codes as the reference encoder.
QrCode nativeEncode(
  List<int> payload,
  EncodeOptions options, {
  bool binary = false,
}) => withCore((arena) {
  final o = arena.struct(encodeOptionsStruct)
    ..setI32('ecc', options.ecc.index)
    ..setI32('min_version', options.minVersion)
    ..setI32('max_version', options.maxVersion)
    ..setI32('mask', options.mask)
    ..setI32('boost_ecc', options.boostEcc ? 1 : 0)
    ..setI32('eci', options.eci.index)
    ..setI32('binary', binary ? 1 : 0);
  final info = arena.struct(encodeInfoStruct);
  final modules = arena.alloc(_maxModules);
  final status = arena.calls.encode(
    arena.bytes(payload),
    payload.length,
    o.address,
    modules,
    _maxModules,
    info.address,
  );
  if (status != 0) {
    throw EncodeException(
      _errors[status] ?? EncodeErrorCode.invalidArgument,
      requiredBits: info.getI32('required_bits'),
      capacityBits: info.getI32('capacity_bits'),
    );
  }
  final size = info.getI32('size');
  return QrCode(
    version: info.getI32('version'),
    ecc: EccLevel.values[info.getI32('ecc')],
    mask: info.getI32('mask'),
    modules: Uint8List.fromList(arena.memory.read(modules, size * size)),
  );
});
