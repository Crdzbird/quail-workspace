import 'package:quail/src/core/c_field.dart';
import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/c_type.dart';

/// `qr_rgba`.
const CStruct rgbaStruct = CStruct('qr_rgba', [
  CField('r', CType.u8),
  CField('g', CType.u8),
  CField('b', CType.u8),
  CField('a', CType.u8),
]);

/// `qr_export_options`.
const CStruct exportOptionsStruct = CStruct('qr_export_options', [
  CField('struct_size', CType.u32),
  CField.nested('fills', rgbaStruct, count: 8),
  CField.nested('background', rgbaStruct),
  CField('background_radius', CType.i32),
  CField('width_px', CType.i32),
  CField('module_points', CType.i32),
  CField('title', CType.pointer),
  CField('title_length', CType.i32),
  CField('description', CType.pointer),
  CField('description_length', CType.i32),
  CField('background_shape', CType.i32),
  CField('palette', CType.pointer),
  CField('palette_length', CType.i32),
  CField('gradient_roles', CType.u32),
  CField('gradient_angle', CType.i32),
  CField('gradient_colors', CType.pointer),
  CField('gradient_stops', CType.pointer),
  CField('gradient_length', CType.i32),
]);

/// `qr_encode_options`.
const CStruct encodeOptionsStruct = CStruct('qr_encode_options', [
  CField('struct_size', CType.u32),
  CField('ecc', CType.i32),
  CField('min_version', CType.i32),
  CField('max_version', CType.i32),
  CField('mask', CType.i32),
  CField('boost_ecc', CType.i32),
  CField('eci', CType.i32),
  CField('binary', CType.i32),
]);

/// `qr_encode_info`.
const CStruct encodeInfoStruct = CStruct('qr_encode_info', [
  CField('struct_size', CType.u32),
  CField('version', CType.i32),
  CField('ecc', CType.i32),
  CField('mask', CType.i32),
  CField('size', CType.i32),
  CField('required_bits', CType.i32),
  CField('capacity_bits', CType.i32),
]);

/// `qr_check`.
const CStruct checkStruct = CStruct('qr_check', [
  CField('value', CType.i32),
  CField('ideal', CType.i32),
  CField('warn', CType.i32),
  CField('fail', CType.i32),
  CField('margin', CType.i32),
]);

/// Number of analyzer checks in `qr_analysis`.
const int coreCheckCount = 7;

/// `qr_analysis`.
const CStruct analysisStruct = CStruct('qr_analysis', [
  CField('struct_size', CType.u32),
  CField('score', CType.i32),
  CField('verdict', CType.i32),
  CField('flags', CType.u32),
  CField('wrong_modules', CType.i32),
  CField('hidden_modules', CType.i32),
  CField.nested('checks', checkStruct, count: coreCheckCount),
]);
