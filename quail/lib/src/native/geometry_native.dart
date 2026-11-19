@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:quail/src/native/geometry_options_struct.dart';

/// Builds the path IR of a symbol; see `qr_geometry_build` in quail.h.
@Native<
  Int32 Function(
    Int32,
    Pointer<Uint8>,
    Int32,
    Pointer<GeometryOptionsStruct>,
    Pointer<Pointer<Void>>,
  )
>(symbol: 'qr_geometry_build', isLeaf: true)
external int qrGeometryBuild(
  int version,
  Pointer<Uint8> modules,
  int modulesLength,
  Pointer<GeometryOptionsStruct> options,
  Pointer<Pointer<Void>> out,
);

/// Builds the module roles of a version; see `qr_roles` in quail.h.
@Native<Int32 Function(Int32, Pointer<Pointer<Void>>)>(
  symbol: 'qr_roles',
  isLeaf: true,
)
external int qrRoles(int version, Pointer<Pointer<Void>> out);
