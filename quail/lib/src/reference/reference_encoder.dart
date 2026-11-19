import 'dart:convert';

import 'package:quail/src/reference/build_symbol.dart';
import 'package:quail/src/reference/codewords.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/eci_policy.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_symbol.dart';
import 'package:quail/src/reference/segment.dart';
import 'package:quail/src/reference/segment_factory.dart';
import 'package:quail/src/reference/segment_mode.dart';
import 'package:quail/src/reference/segmenter.dart';
import 'package:quail/src/reference/symbol_geometry.dart';
import 'package:quail/src/reference/utf8_points.dart';

const List<int> _groupVersion = [1, 10, 27];

int _group(int version) => version <= 9 ? 0 : (version <= 26 ? 1 : 2);

/// Encodes one plan per version group (1-9, 10-26, 27-40), choosing the
/// smallest fitting version. Throws [EncodeException] on failure.
QrSymbol encodePlans(List<List<Segment>> plans, EncodeOptions options) {
  if (!options.isValid) {
    throw const EncodeException(EncodeErrorCode.invalidArgument);
  }
  if (plans.first.every((s) => s.mode == SegmentMode.eci || s.numChars == 0)) {
    throw const EncodeException(EncodeErrorCode.emptyPayload);
  }
  for (var v = options.minVersion; v <= options.maxVersion; v++) {
    final plan = plans[_group(v)];
    final bits = segmentsBitLength(plan, v);
    if (bits < 0 || bits > numDataCodewords(options.ecc, v) * 8) {
      continue;
    }
    var ecc = options.ecc;
    for (final stronger in EccLevel.values.skip(options.ecc.index + 1)) {
      final fits = bits <= numDataCodewords(stronger, v) * 8;
      ecc = options.boostEcc && fits ? stronger : ecc;
    }
    return buildSymbol(plan, v, ecc, options.mask);
  }
  final last = options.maxVersion;
  throw EncodeException(
    EncodeErrorCode.capacityExceeded,
    requiredBits: segmentsBitLength(plans[_group(last)], last),
    capacityBits: numDataCodewords(options.ecc, last) * 8,
  );
}

/// Encodes caller-built [segments] unchanged.
QrSymbol encodeSegments(List<Segment> segments, EncodeOptions options) =>
    encodePlans([segments, segments, segments], options);

/// Encodes [data] as one byte segment without ECI.
QrSymbol encodeBinary(List<int> data, EncodeOptions options) =>
    encodeSegments([makeBytes(data)], options);

/// Encodes UTF-8 [bytes] with optimal segmentation (ADR 0005).
QrSymbol encodeUtf8(List<int> bytes, EncodeOptions options) {
  final points = decodeUtf8(bytes);
  if (points == null) {
    throw const EncodeException(EncodeErrorCode.invalidUtf8);
  }
  final nonAscii = points.any((p) => p.value > 0x7F);
  final eci =
      options.eci == EciPolicy.always ||
      (options.eci == EciPolicy.auto && nonAscii);
  return encodePlans([
    for (final version in _groupVersion)
      [if (eci) makeEci(26), ...segmentOptimally(bytes, points, version)],
  ], options);
}

/// Encodes [text]; throws [EncodeException] with
/// [EncodeErrorCode.invalidUtf8] when it has an unpaired surrogate.
QrSymbol encodeText(String text, EncodeOptions options) {
  final runes = text.runes;
  if (runes.any((r) => r >= 0xD800 && r <= 0xDFFF)) {
    throw const EncodeException(EncodeErrorCode.invalidUtf8);
  }
  return encodeUtf8(utf8.encode(text), options);
}
