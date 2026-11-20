import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:test/test.dart';

/// Matches a call that throws an [EncodeException] with [code].
Matcher fails(EncodeErrorCode code) =>
    throwsA(isA<EncodeException>().having((e) => e.code, 'code', code));
