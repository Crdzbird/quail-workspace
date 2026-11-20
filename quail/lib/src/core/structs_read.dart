import 'package:quail/src/core/c_field.dart';
import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/c_type.dart';

/// `qr_frame`.
const CStruct frameStruct = CStruct('qr_frame', [
  CField('struct_size', CType.u32),
  CField('pixels', CType.pointer),
  CField('length', CType.i64),
  CField('width', CType.i32),
  CField('height', CType.i32),
  CField('row_stride', CType.i32),
  CField('format', CType.i32),
  CField('rotation', CType.i32),
  CField('crop_left', CType.i32),
  CField('crop_top', CType.i32),
  CField('crop_width', CType.i32),
  CField('crop_height', CType.i32),
]);

/// `qr_read_options`.
const CStruct readOptionsStruct = CStruct('qr_read_options', [
  CField('struct_size', CType.u32),
  CField('formats', CType.i32),
  CField('try_harder', CType.i32),
  CField('try_rotate', CType.i32),
  CField('try_invert', CType.i32),
  CField('try_downscale', CType.i32),
  CField('is_pure', CType.i32),
  CField('return_errors', CType.i32),
  CField('binarizer', CType.i32),
  CField('downscale_threshold', CType.i32),
  CField('downscale_factor', CType.i32),
  CField('max_symbols', CType.i32),
  CField('second_chance', CType.i32),
  CField('hint_hidden', CType.pointer),
  CField('hint_hidden_length', CType.i64),
]);

/// `qr_quality`.
const CStruct qualityStruct = CStruct('qr_quality', [
  CField('struct_size', CType.u32),
  CField('sharpness', CType.f64),
  CField('contrast', CType.f64),
  CField('brightness', CType.f64),
  CField('glare', CType.f64),
]);
