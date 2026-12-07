import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

final RegExp _inlinePattern = RegExp(
  r'\[\[([^\[\]]+)\]\]|\*\*([^*]+)\*\*|\*([^*]+)\*',
);

/// Builds spans for a single line of note content: `[[wikilink]]` becomes a
/// tappable colored span, `**bold**` and `*italic*` get basic styling.
/// Everything else stays plain text — this is intentionally not a full
/// Markdown renderer (see ARCHITECTURE.md).
List<InlineSpan> buildInlineSpans({
  required BuildContext context,
  required String text,
  required TextStyle? baseStyle,
  required ValueChanged<String> onWikilinkTap,
}) {
  final spans = <InlineSpan>[];
  var lastEnd = 0;
  final linkStyle = baseStyle?.copyWith(
    color: Theme.of(context).colorScheme.primary,
    decoration: TextDecoration.underline,
  );

  for (final match in _inlinePattern.allMatches(text)) {
    if (match.start > lastEnd) {
      spans.add(
        TextSpan(text: text.substring(lastEnd, match.start), style: baseStyle),
      );
    }
    final wikilinkTitle = match.group(1);
    final boldText = match.group(2);
    final italicText = match.group(3);

    if (wikilinkTitle != null) {
      final title = wikilinkTitle.trim();
      spans.add(
        TextSpan(
          text: title,
          style: linkStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () => onWikilinkTap(title),
        ),
      );
    } else if (boldText != null) {
      spans.add(
        TextSpan(
          text: boldText,
          style: baseStyle?.copyWith(fontWeight: FontWeight.bold),
        ),
      );
    } else if (italicText != null) {
      spans.add(
        TextSpan(
          text: italicText,
          style: baseStyle?.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }
    lastEnd = match.end;
  }
  if (lastEnd < text.length) {
    spans.add(TextSpan(text: text.substring(lastEnd), style: baseStyle));
  }
  return spans;
}
