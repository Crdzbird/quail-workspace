import 'package:quail/src/core/core.dart';

export 'package:quail/src/core/core.dart' show quailAbiMajor;

/// The packed `(major << 16) | minor` ABI version of the loaded core.
int quailAbiVersion() => core.abiVersion();

/// Whether the loaded core matches [quailAbiMajor].
bool quailAbiCompatible() => quailAbiVersion() >> 16 == quailAbiMajor;

/// Whether the loaded core contains the reader.
bool quailHasReader() => core.hasReader() == 1;
