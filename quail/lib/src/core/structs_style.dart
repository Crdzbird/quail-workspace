import 'package:quail/src/core/c_field.dart';
import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/c_type.dart';

/// `qr_module_style`.
const CStruct moduleStyleStruct = CStruct('qr_module_style', [
  CField('shape', CType.i32),
  CField('scale', CType.i32),
  CField('radius', CType.i32),
]);

/// `qr_eye_style`.
const CStruct eyeStyleStruct = CStruct('qr_eye_style', [
  CField('shape', CType.i32),
  CField('radii', CType.i32, count: 4),
  CField('mirror', CType.i32),
]);

/// `qr_geometry_options`.
const CStruct geometryOptionsStruct = CStruct('qr_geometry_options', [
  CField('struct_size', CType.u32),
  CField('quiet_zone', CType.i32),
  CField.nested('data', moduleStyleStruct),
  CField('timing_as_data', CType.i32),
  CField.nested('timing', moduleStyleStruct),
  CField.nested('finder_frame', eyeStyleStruct),
  CField.nested('finder_ball', eyeStyleStruct),
  CField.nested('alignment_frame', eyeStyleStruct),
  CField.nested('alignment_ball', eyeStyleStruct),
  CField('silhouette', CType.i32),
  CField('decoration_seed', CType.u32),
  CField('hidden', CType.pointer),
  CField('hidden_length', CType.i32),
  CField('silhouette_param', CType.i32),
  CField('silhouette_points', CType.pointer),
  CField('silhouette_point_count', CType.i32),
  CField('silhouette_fit', CType.i32),
  CField('outer_padding', CType.i32),
  CField('silhouette_placement', CType.i32),
  CField('decoration_pattern', CType.i32),
  CField('ring_band', CType.i32),
  CField('palette_size', CType.i32),
  CField('palette_seed', CType.u32),
  CField('pattern_style', CType.i32),
  CField('pattern_pitch', CType.i32),
  CField('pattern_light', CType.i32),
  CField('pattern_dark', CType.i32),
  CField('pattern_finders', CType.i32),
]);

/// `qr_logo_options`.
const CStruct logoOptionsStruct = CStruct('qr_logo_options', [
  CField('struct_size', CType.u32),
  CField('center_x', CType.i32),
  CField('center_y', CType.i32),
  CField('width', CType.i32),
  CField('height', CType.i32),
  CField('shape', CType.i32),
  CField('corner_radius', CType.i32),
  CField('padding', CType.i32),
  CField('budget_numerator', CType.i32),
  CField('budget_denominator', CType.i32),
  CField('keep_alignment', CType.i32),
  CField('artwork', CType.pointer),
  CField('artwork_width', CType.i32),
  CField('artwork_height', CType.i32),
]);

/// `qr_logo_result`.
const CStruct logoResultStruct = CStruct('qr_logo_result', [
  CField('struct_size', CType.u32),
  CField('verdict', CType.i32),
  CField('worst_affected', CType.i32),
  CField('allowed', CType.i32),
  CField('max_width', CType.i32),
  CField('max_height', CType.i32),
  CField('kept_alignment', CType.i32),
]);

/// `qr_envelope_input`.
const CStruct envelopeInputStruct = CStruct('qr_envelope_input', [
  CField('struct_size', CType.u32),
  CField('logo', CType.i32),
  CField('contrast_milli', CType.i32),
  CField('module_pixels_milli', CType.i32),
  CField('inverted', CType.i32),
  CField('unmeasured', CType.i32),
]);
