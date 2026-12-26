import 'dart:typed_data';

import 'package:quail/src/gf/gf256.dart';

/// The Cauchy matrix entry for parity row [r] and data page [c] of a
/// group with [m] parity pages (ADR 0082): 1 / (r + m + c) in GF(2^8).
/// Every square part of a Cauchy matrix is invertible, so any [m] lost
/// pages of a group can be solved.
int cauchy(int r, int c, int m) => gfInv(r ^ (m + c));

/// Adds [coefficient] times [source] to [into], byte by byte in GF(2^8).
void mulAdd(Uint8List into, List<int> source, int coefficient) {
  for (var i = 0; i < into.length; i++) {
    into[i] ^= gfMul(coefficient, source[i]);
  }
}

/// Parity row [r] of [data], a group's chunks in one slot, with [m]
/// parity pages.
Uint8List parityChunk(List<Uint8List> data, int r, int m) {
  final out = Uint8List(data.first.length);
  for (var c = 0; c < data.length; c++) {
    mulAdd(out, data[c], cauchy(r, c, m));
  }
  return out;
}

Uint8List _known(List<Uint8List?> data, Uint8List parity, int r, int m) {
  final rhs = Uint8List.fromList(parity);
  for (var c = 0; c < data.length; c++) {
    final chunk = data[c];
    if (chunk != null) {
      mulAdd(rhs, chunk, cauchy(r, c, m));
    }
  }
  return rhs;
}

/// [data] of one slot of a group with the null chunks solved from
/// [parity] (null where lost), or null when too many are lost.
List<Uint8List>? solveStripe(List<Uint8List?> data, List<Uint8List?> parity) {
  final m = parity.length;
  final lost = [
    for (var c = 0; c < data.length; c++)
      if (data[c] == null) c,
  ];
  final rows = [
    for (var r = 0; r < m; r++)
      if (parity[r] != null) r,
  ];
  if (lost.length > rows.length) {
    return null;
  }
  final e = lost.length;
  final a = [
    for (final r in rows.take(e)) [for (final c in lost) cauchy(r, c, m)],
  ];
  final b = [for (final r in rows.take(e)) _known(data, parity[r]!, r, m)];
  for (var col = 0; col < e; col++) {
    final pivot = gfInv(a[col][col]);
    for (var j = 0; j < e; j++) {
      a[col][j] = gfMul(a[col][j], pivot);
    }
    final scaled = Uint8List(b[col].length);
    mulAdd(scaled, b[col], pivot);
    b[col] = scaled;
    for (var i = 0; i < e; i++) {
      final f = a[i][col];
      if (i == col || f == 0) {
        continue;
      }
      for (var j = 0; j < e; j++) {
        a[i][j] ^= gfMul(f, a[col][j]);
      }
      mulAdd(b[i], b[col], f);
    }
  }
  return [for (var c = 0; c < data.length; c++) data[c] ?? b[lost.indexOf(c)]];
}
