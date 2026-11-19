@DefaultAsset('package:quail/src/native/quail_native.dart')
library;

import 'dart:ffi';

import 'package:quail/src/native/frame_struct.dart';
import 'package:quail/src/native/read_options_struct.dart';

/// Reads every symbol in a frame; see `qr_read`. Not a leaf call, so a long
/// decode never blocks garbage collection in other isolates (ADR 0008).
@Native<
  Int32 Function(
    Pointer<FrameStruct>,
    Pointer<ReadOptionsStruct>,
    Pointer<Pointer<Void>>,
  )
>(symbol: 'qr_read')
external int qrRead(
  Pointer<FrameStruct> frame,
  Pointer<ReadOptionsStruct> options,
  Pointer<Pointer<Void>> out,
);
