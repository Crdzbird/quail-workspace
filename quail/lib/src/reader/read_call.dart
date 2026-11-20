import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/struct_ref.dart';
import 'package:quail/src/core/structs_read.dart';
import 'package:quail/src/reader/frame_struct_fill.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_options.dart';

int _flag(bool value) => value ? 1 : 0;

/// The arguments of one `qr_read` call, laid out in an arena.
typedef ReadCall = ({StructRef frame, StructRef options, int out});

/// Writes the frame, the options [o] and the out slot of a `qr_read` call
/// over [pixels] laid out as [frame] into [arena].
ReadCall writeReadCall(
  CoreArena arena,
  NativeFrame pixels,
  FrameView frame,
  QrReadOptions o,
) {
  final options = arena.struct(readOptionsStruct)
    ..setI32('formats', o.formats.fold(0, (bits, f) => bits | f.bit))
    ..setI32('try_harder', _flag(o.tryHarder))
    ..setI32('try_rotate', _flag(o.tryRotate))
    ..setI32('try_invert', _flag(o.tryInvert))
    ..setI32('try_downscale', _flag(o.tryDownscale))
    ..setI32('is_pure', _flag(o.isPure))
    ..setI32('return_errors', _flag(o.returnErrors))
    ..setI32('binarizer', o.binarizer.index)
    ..setI32('downscale_threshold', o.downscaleThreshold)
    ..setI32('downscale_factor', o.downscaleFactor)
    ..setI32('max_symbols', o.maxSymbols)
    ..setI32('second_chance', _flag(o.secondChance));
  final hint = o.hiddenModules;
  if (hint != null && hint.isNotEmpty) {
    options
      ..setPointer('hint_hidden', arena.bytes(hint))
      ..setI64('hint_hidden_length', hint.length);
  }
  return (
    frame: fillFrame(arena, pixels, frame),
    options: options,
    out: arena.slot(),
  );
}
