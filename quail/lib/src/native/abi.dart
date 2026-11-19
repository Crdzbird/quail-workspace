import 'package:quail/src/native/quail_native.dart';

/// The C ABI major version these bindings were written against.
const int quailAbiMajor = 0;

/// The packed `(major << 16) | minor` ABI version of the loaded library.
int quailAbiVersion() => qrAbiVersion();

/// Whether the loaded library matches [quailAbiMajor].
bool quailAbiCompatible() => quailAbiVersion() >> 16 == quailAbiMajor;

/// Whether the loaded library contains the reader.
bool quailHasReader() => qrHasReader() == 1;
