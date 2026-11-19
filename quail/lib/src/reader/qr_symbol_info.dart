import 'package:quail/src/reader/qr_content_type.dart';
import 'package:quail/src/reader/qr_format.dart';
import 'package:quail/src/reader/qr_structured_append.dart';
import 'package:quail/src/reference/ecc_level.dart';

/// Symbol metadata of a read result (R13).
final class QrSymbolInfo {
  /// Creates metadata.
  const factory({
    required String formatName,
    required QrFormat? format,
    required String symbologyId,
    required int? version,
    required EccLevel? ecc,
    required int? mask,
    required double? unusedEcc,
    required int orientation,
    required bool mirrored,
    required bool inverted,
    required bool readerInit,
    required QrContentType contentType,
    QrStructuredAppend? structuredAppend,
    bool secondChance,
  }) = QrSymbolInfo._;

  const new _({
    required this.formatName,
    required this.format,
    required this.symbologyId,
    required this.version,
    required this.ecc,
    required this.mask,
    required this.unusedEcc,
    required this.orientation,
    required this.mirrored,
    required this.inverted,
    required this.readerInit,
    required this.contentType,
    this.structuredAppend,
    this.secondChance = false,
  });

  /// zxing-cpp's name of the format, for example `QR Code`.
  final String formatName;

  /// The format, or null for one quail does not list.
  final QrFormat? format;

  /// ISO/IEC 15424 symbology identifier, for example `]Q1`.
  final String symbologyId;

  /// QR version 1 to 40, when known.
  final int? version;

  /// Error correction level, when known.
  final EccLevel? ecc;

  /// Mask pattern 0 to 7, when known.
  final int? mask;

  /// Share of the error correction capacity left unused (0 to 1); low
  /// values mean the symbol barely decoded.
  final double? unusedEcc;

  /// Rotation of the symbol in the image, in degrees.
  final int orientation;

  /// The symbol was mirrored.
  final bool mirrored;

  /// The symbol was light on dark.
  final bool inverted;

  /// The symbol is a reader programming symbol.
  final bool readerInit;

  /// What kind of data it carries.
  final QrContentType contentType;

  /// Structured-append position, if any.
  final QrStructuredAppend? structuredAppend;

  /// Whether quail's second chance decoded it (ADR 0018).
  final bool secondChance;
}
