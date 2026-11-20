import 'package:meta/meta.dart';
import 'package:quail/src/source/qr_lens_facing.dart';
import 'package:quail/src/source/qr_lens_type.dart';

/// One selectable lens or camera of a source.
@immutable
final class QrLens {
  /// Creates a lens description.
  const factory(String id, {required QrLensFacing facing, QrLensType type}) =
      QrLens._;

  const new _(this.id, {required this.facing, this.type = QrLensType.unknown});

  /// The source's identifier for the lens.
  final String id;

  /// Which way it faces.
  final QrLensFacing facing;

  /// Its kind, or [QrLensType.unknown].
  final QrLensType type;

  @override
  bool operator ==(Object other) =>
      other is QrLens &&
      other.id == id &&
      other.facing == facing &&
      other.type == type;

  @override
  int get hashCode => Object.hash(id, facing, type);

  @override
  String toString() => 'QrLens($id, ${facing.name}, ${type.name})';
}
