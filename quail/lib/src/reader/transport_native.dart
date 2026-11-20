import 'package:quail/src/reader/isolate_transport.dart';
import 'package:quail/src/reader/reader_transport.dart';

/// A worker isolate.
Future<ReaderTransport> spawnTransport() => IsolateTransport.spawn();
