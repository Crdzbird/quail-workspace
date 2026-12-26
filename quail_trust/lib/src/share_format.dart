import 'dart:convert';

import 'package:cryptography/dart.dart';

/// The text that starts every share (ADR 0084).
const String sharePrefix = 'QSHARE:';

/// The format version, the first byte.
const int shareVersion = 1;

/// Bytes before the share values: version, 4 byte id, threshold, count
/// and index.
const int shareHeader = 8;

/// Bytes of the checksum at the end of each share.
const int shareCheck = 4;

/// Bytes of the payload tag shared along with the payload.
const int shareTag = 8;

/// The checksum of a share's [bytes]: the first 4 bytes of their SHA-256.
List<int> shareChecksum(List<int> bytes) =>
    const DartSha256().hashSync(bytes).bytes.sublist(0, shareCheck);

/// The tag that proves a restored [payload] whole: the first 8 bytes of
/// the SHA-256 of `quail-share-v1` and the payload.
List<int> payloadTag(List<int> payload) => const DartSha256()
    .hashSync([...utf8.encode('quail-share-v1'), ...payload])
    .bytes
    .sublist(0, shareTag);
