import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/core_memory.dart';
import 'package:quail/src/core/web/image_memory.dart';

/// A [CoreCalls] whose memory is an [ImageMemory], so the arena code that
/// lays out structs can build a call image. It calls nothing itself.
final class ImageCalls implements CoreCalls {
  /// Calls over [image].
  const factory(ImageMemory image) = ImageCalls._;

  const new _(this.image);

  /// The image being built.
  final ImageMemory image;

  @override
  CoreMemory get memory => image;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('An image call runs in the reader worker.');
}
