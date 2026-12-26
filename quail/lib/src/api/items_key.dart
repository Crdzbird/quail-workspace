import 'package:meta/meta.dart';

/// Compares a collection by its elements, in order or, when [unordered],
/// as a set; value types use it inside their equality records.
@immutable
final class ItemsKey {
  /// A key for [items].
  factory(Iterable<Object?> items, {bool unordered = false}) =>
      ItemsKey._(List.unmodifiable(items), unordered: unordered);

  const new _(this.items, {required this.unordered});

  /// The elements.
  final List<Object?> items;

  /// Whether order is ignored.
  final bool unordered;

  @override
  bool operator ==(Object other) =>
      other is ItemsKey &&
      other.unordered == unordered &&
      other.items.length == items.length &&
      (unordered
          ? items.every(other.items.contains)
          : Iterable<int>.generate(items.length)
                .every((i) => items[i] == other.items[i]));

  @override
  int get hashCode =>
      unordered ? Object.hashAllUnordered(items) : Object.hashAll(items);
}
