@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:quail/src/native/encode_info_struct.dart';
import 'package:quail/src/native/encode_options_struct.dart';

/// Encodes a payload into one byte per module; see `qr_encode` in quail.h.
@Native<
  Int32 Function(
    Pointer<Uint8>,
    Int32,
    Pointer<EncodeOptionsStruct>,
    Pointer<Uint8>,
    Int32,
    Pointer<EncodeInfoStruct>,
  )
>(symbol: 'qr_encode', isLeaf: true)
external int qrEncode(
  Pointer<Uint8> data,
  int length,
  Pointer<EncodeOptionsStruct> options,
  Pointer<Uint8> modules,
  int modulesCapacity,
  Pointer<EncodeInfoStruct> info,
);
