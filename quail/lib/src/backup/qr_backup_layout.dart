import 'package:meta/meta.dart';

/// How a paper backup spreads a file over pages of codes (ADR 0082): the
/// file in chunks of [chunkSize] bytes, [perPage] codes a page, and pages
/// in groups of up to [groupPages] data pages followed by [parityPages]
/// parity pages. Slot s of a parity page holds Reed-Solomon parity of
/// slot s of its group's data pages, so a group survives the loss of any
/// [parityPages] of its pages.
@immutable
final class QrBackupLayout {
  /// Creates a layout.
  const factory({
    required int length,
    required int chunkSize,
    required int perPage,
    required int groupPages,
    required int parityPages,
  }) = QrBackupLayout._;

  const new _({
    required this.length,
    required this.chunkSize,
    required this.perPage,
    required this.groupPages,
    required this.parityPages,
  });

  /// Bytes in the file.
  final int length;

  /// File bytes per code.
  final int chunkSize;

  /// Codes on a full page.
  final int perPage;

  /// Data pages in a full group.
  final int groupPages;

  /// Parity pages after each group.
  final int parityPages;

  /// Chunks in the file, the last padded with zeros.
  int get chunks => (length + chunkSize - 1) ~/ chunkSize;

  /// Pages that carry file data.
  int get dataPages => (chunks + perPage - 1) ~/ perPage;

  /// Groups of pages.
  int get groups => (dataPages + groupPages - 1) ~/ groupPages;

  /// Pages in the backup, data and parity.
  int get pages => dataPages + groups * parityPages;

  /// The group of [page].
  int groupOf(int page) => page ~/ (groupPages + parityPages);

  /// Data pages in group [g]; only the last group may have fewer.
  int dataIn(int g) {
    final left = dataPages - g * groupPages;
    return left < groupPages ? left : groupPages;
  }

  /// The place of [page] in its group: data pages first, then parity.
  int placeOf(int page) => page - groupOf(page) * (groupPages + parityPages);

  /// Whether [page] holds parity.
  bool isParity(int page) => placeOf(page) >= dataIn(groupOf(page));

  /// The chunk in slot [slot] of data page number [w] of group [g], or -1
  /// past the end of the file.
  int chunkOf(int g, int w, int slot) {
    final c = (g * groupPages + w) * perPage + slot;
    return c < chunks ? c : -1;
  }

  /// Codes printed on [page]: slots with a chunk, or for parity every slot
  /// of the group's first page.
  int codesOn(int page) {
    final g = groupOf(page);
    final w = isParity(page) ? 0 : placeOf(page);
    final left = chunks - (g * groupPages + w) * perPage;
    return left < perPage ? left : perPage;
  }

  /// Whether every count fits the code header and the parity field.
  bool get valid =>
      length > 0 &&
      chunkSize > 0 &&
      chunkSize < 0x10000 &&
      perPage > 0 &&
      perPage < 256 &&
      groupPages > 0 &&
      parityPages >= 0 &&
      groupPages < 256 &&
      groupPages + parityPages <= 256 &&
      pages < 0x10000;
}
