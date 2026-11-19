import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/native/encode_info_struct.dart';
import 'package:quail/src/native/encode_options_struct.dart';
import 'package:quail/src/native/quail_native.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_symbol.dart';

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
QrSymbol nativeEncode(
  List<int> payload,
  EncodeOptions options, {
  bool binary = false,
}) {
  return using((arena) {
    final data = arena<Uint8>(payload.length + 1);
    data.asTypedList(payload.length).setAll(0, payload);
    final o = arena<EncodeOptionsStruct>();
    o.ref
      ..structSize = sizeOf<EncodeOptionsStruct>()
      ..ecc = options.ecc.index
      ..minVersion = options.minVersion
      ..maxVersion = options.maxVersion
      ..mask = options.mask
      ..boostEcc = options.boostEcc ? 1 : 0
      ..eci = options.eci.index
      ..binary = binary ? 1 : 0;
    final info = arena<EncodeInfoStruct>();
    info.ref.structSize = sizeOf<EncodeInfoStruct>();
    final modules = arena<Uint8>(_maxModules);
    final status = qrEncode(
      data,
      payload.length,
      o,
      modules,
      _maxModules,
      info,
    );
    if (status != 0) {
      throw EncodeException(
        _errors[status] ?? EncodeErrorCode.invalidArgument,
        requiredBits: info.ref.requiredBits,
        capacityBits: info.ref.capacityBits,
      );
    }
    final size = info.ref.size;
    return QrSymbol(
      version: info.ref.version,
      ecc: EccLevel.values[info.ref.ecc],
      mask: info.ref.mask,
      modules: Uint8List.fromList(modules.asTypedList(size * size)),
    );
  });
}
