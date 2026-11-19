import 'dart:ffi';

import 'package:quail/src/native/encode_info_struct.dart';
import 'package:quail/src/native/encode_options_struct.dart';

/// Returns the packed C ABI version of the loaded library.
@Native<Uint32 Function()>(symbol: 'qr_abi_version', isLeaf: true)
external int qrAbiVersion();

/// Returns 1 when the library was built with the reader.
@Native<Int32 Function()>(symbol: 'qr_has_reader', isLeaf: true)
external int qrHasReader();

/// M0 spike: decodes the first QR code in a gray8 image.
@Native<
  Int32 Function(
    Pointer<Uint8>,
    Int32,
    Int32,
    Int32,
    Pointer<Uint8>,
    Int32,
    Pointer<Int32>,
  )
>(symbol: 'qr_spike_decode_gray8')
external int qrSpikeDecodeGray8(
  Pointer<Uint8> pixels,
  int width,
  int height,
  int rowStride,
  Pointer<Uint8> text,
  int textCapacity,
  Pointer<Int32> textLength,
);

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
>(symbol: 'qr_encode')
external int qrEncode(
  Pointer<Uint8> data,
  int length,
  Pointer<EncodeOptionsStruct> options,
  Pointer<Uint8> modules,
  int modulesCapacity,
  Pointer<EncodeInfoStruct> info,
);
