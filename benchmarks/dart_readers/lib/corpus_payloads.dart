const String _medium =
    'Quail reader corpus: medium payload with Unicode '
    '\u00E9\u6F22\u5B57 and punctuation, 1234567890.';

/// The texts of the generated corpus, by payload index.
final List<String> corpusPayloads = [
  'https://example.com/quail/m7?id=42',
  _medium,
  'LONG PAYLOAD FOR VERSION SPREAD 0123456789 abcdef ${'q' * 380}',
];
