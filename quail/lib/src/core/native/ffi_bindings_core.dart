@DefaultAsset('package:quail/src/core/native/ffi_bindings_core.dart')
library;

import 'dart:ffi';

/// `qr_abi_version`.
@Native<Uint32 Function()>(symbol: 'qr_abi_version', isLeaf: true)
external int qrAbiVersion();

/// `qr_has_reader`.
@Native<Int32 Function()>(symbol: 'qr_has_reader', isLeaf: true)
external int qrHasReader();

/// `qr_status_message`.
@Native<IntPtr Function(Int32)>(symbol: 'qr_status_message', isLeaf: true)
external int qrStatusMessage(int status);

/// `qr_buffer_data`.
@Native<IntPtr Function(IntPtr)>(symbol: 'qr_buffer_data', isLeaf: true)
external int qrBufferData(int buffer);

/// `qr_buffer_size`.
@Native<Int64 Function(IntPtr)>(symbol: 'qr_buffer_size', isLeaf: true)
external int qrBufferSize(int buffer);

/// `qr_buffer_free`.
@Native<Void Function(IntPtr)>(symbol: 'qr_buffer_free', isLeaf: true)
external void qrBufferFree(int buffer);

/// `qr_encode`.
@Native<Int32 Function(IntPtr, Int32, IntPtr, IntPtr, Int32, IntPtr)>(
  symbol: 'qr_encode',
  isLeaf: true,
)
external int qrEncode(int data, int length, int o, int m, int cap, int info);

/// `qr_geometry_build`.
@Native<Int32 Function(Int32, IntPtr, Int32, IntPtr, IntPtr)>(
  symbol: 'qr_geometry_build',
  isLeaf: true,
)
external int qrGeometryBuild(int version, int m, int length, int o, int out);

/// `qr_roles`.
@Native<Int32 Function(Int32, IntPtr)>(symbol: 'qr_roles', isLeaf: true)
external int qrRoles(int version, int out);

/// `qr_logo_solve`.
@Native<Int32 Function(Int32, Int32, IntPtr, IntPtr, IntPtr)>(
  symbol: 'qr_logo_solve',
  isLeaf: true,
)
external int qrLogoSolve(int version, int ecc, int o, int result, int out);
