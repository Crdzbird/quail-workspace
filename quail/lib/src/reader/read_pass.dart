import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/native/frame_struct.dart';
import 'package:quail/src/native/native_buffer.dart';
import 'package:quail/src/native/read_native.dart';
import 'package:quail/src/native/read_options_struct.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_options.dart';

int _flag(bool value) => value ? 1 : 0;

/// Runs one reader pass over [pixels] laid out as [frame] and returns the
/// raw result buffer. Throws a `QuailException` for rejected input.
Uint8List readPass(NativeFrame pixels, FrameView frame, QrReadOptions o) =>
    using((arena) {
      ensureAbi();
      final f = arena<FrameStruct>()
        ..ref.structSize = sizeOf<FrameStruct>()
        ..ref.pixels = pixels.pointer
        ..ref.length = pixels.length
        ..ref.width = frame.width
        ..ref.height = frame.height
        ..ref.rowStride = frame.rowStride
        ..ref.format = frame.format.index
        ..ref.rotation = frame.rotation
        ..ref.cropLeft = frame.crop?.left ?? 0
        ..ref.cropTop = frame.crop?.top ?? 0
        ..ref.cropWidth = frame.crop?.width ?? 0
        ..ref.cropHeight = frame.crop?.height ?? 0;
      final options = arena<ReadOptionsStruct>()
        ..ref.structSize = sizeOf<ReadOptionsStruct>()
        ..ref.formats = o.formatBits
        ..ref.tryHarder = _flag(o.tryHarder)
        ..ref.tryRotate = _flag(o.tryRotate)
        ..ref.tryInvert = _flag(o.tryInvert)
        ..ref.tryDownscale = _flag(o.tryDownscale)
        ..ref.isPure = _flag(o.isPure)
        ..ref.returnErrors = _flag(o.returnErrors)
        ..ref.binarizer = o.binarizer.index
        ..ref.downscaleThreshold = o.downscaleThreshold
        ..ref.downscaleFactor = o.downscaleFactor
        ..ref.maxSymbols = o.maxSymbols;
      final out = arena<Pointer<Void>>();
      checkStatus(qrRead(f, options, out), 'read');
      return copyBuffer(out.value);
    });
