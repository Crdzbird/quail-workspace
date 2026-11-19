/// The rest of [text] after [prefix] (compared ignoring case), or null.
String? afterPrefix(String text, String prefix) =>
    text.length >= prefix.length &&
        text.substring(0, prefix.length).toUpperCase() == prefix.toUpperCase()
    ? text.substring(prefix.length)
    : null;

/// Whether [text] contains a control character other than tab, CR or LF.
bool hasControl(String text) => text.codeUnits.any(
  (c) => (c < 0x20 && c != 9 && c != 10 && c != 13) || c == 0x7F,
);
