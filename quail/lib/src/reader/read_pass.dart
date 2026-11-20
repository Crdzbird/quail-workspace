import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/native/frame_struct.dart';
import 'package:quail/src/native/native_buffer.dart';
import 'package:quail/src/native/read_native.dart';
import 'package:quail/src/native/read_options_struct.dart';
import 'package:quail/src/reader/frame_struct_fill.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_options.dart';

int _flag(bool value) => value ? 1 : 0;

/// Runs one reader pass over [pixels] laid out as [frame] and returns the
/// raw result buffer. Throws a `QuailException` for rejected input.
Uint8List readPass(NativeFrame pixels, FrameView frame, QrReadOptions o) =>
    using((arena) {
      ensureAbi();
      final f = arena<FrameStruct>();
      fillFrame(f, pixels, frame);
      final options = arena<ReadOptionsStruct>()
        ..ref.structSize = sizeOf<ReadOptionsStruct>()
        ..ref.formats = o.formats.fold(0, (bits, f) => bits | f.bit)
        ..ref.tryHarder = _flag(o.tryHarder)
        ..ref.tryRotate = _flag(o.tryRotate)
        ..ref.tryInvert = _flag(o.tryInvert)
        ..ref.tryDownscale = _flag(o.tryDownscale)
        ..ref.isPure = _flag(o.isPure)
        ..ref.returnErrors = _flag(o.returnErrors)
        ..ref.binarizer = o.binarizer.index
        ..ref.downscaleThreshold = o.downscaleThreshold
        ..ref.downscaleFactor = o.downscaleFactor
        ..ref.maxSymbols = o.maxSymbols
        ..ref.secondChance = _flag(o.secondChance);
      final hint = o.hiddenModules;
      if (hint != null && hint.isNotEmpty) {
        final memory = arena<Uint8>(hint.length)
          ..asTypedList(hint.length).setAll(0, hint);
        options.ref
          ..hintHidden = memory
          ..hintHiddenLength = hint.length;
      }
      final out = arena<Pointer<Void>>();
      checkStatus(qrRead(f, options, out), 'read');
      return copyBuffer(out.value);
    });
