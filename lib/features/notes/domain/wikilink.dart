/// Matches `[[Some Title]]` occurrences in note content.
final RegExp wikilinkPattern = RegExp(r'\[\[([^\[\]]+)\]\]');

/// Titles referenced via `[[...]]` in [content], trimmed and de-duplicated
/// (case-insensitive), in first-seen order.
List<String> extractWikilinkTitles(String content) {
  final seen = <String>{};
  final titles = <String>[];
  for (final match in wikilinkPattern.allMatches(content)) {
    final title = match.group(1)!.trim();
    if (title.isEmpty) continue;
    final key = title.toLowerCase();
    if (seen.add(key)) titles.add(title);
  }
  return titles;
}

/// Matches an unclosed `[[partial title` right before the cursor, so the
/// editor can offer autocomplete. Returns the partial text typed so far, or
/// null if the cursor isn't inside an open wikilink.
String? openWikilinkQueryBefore(String text, int cursorPosition) {
  final upToCursor = text.substring(0, cursorPosition);
  final openIndex = upToCursor.lastIndexOf('[[');
  if (openIndex == -1) return null;

  final afterOpen = upToCursor.substring(openIndex + 2);
  if (afterOpen.contains(']]') || afterOpen.contains('\n')) return null;
  return afterOpen;
}
