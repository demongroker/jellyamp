/// P1: settings search — pure matcher so it can be unit-tested without widgets.
///
/// A query is split on whitespace; every token must appear (case-insensitive
/// substring) in the entry's label or its keyword list. An empty query matches
/// everything, so the screen keeps its normal appearance until the user types.
List<int> filterSettingsEntries({
  required List<String> labels,
  required List<List<String>> keywords,
  required String query,
}) {
  assert(labels.length == keywords.length);
  final tokens = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty)
      .toList();
  if (tokens.isEmpty) return List<int>.generate(labels.length, (i) => i);

  final matches = <int>[];
  for (var i = 0; i < labels.length; i++) {
    final haystack = '${labels[i]} ${keywords[i].join(' ')}'.toLowerCase();
    if (tokens.every(haystack.contains)) matches.add(i);
  }
  return matches;
}
