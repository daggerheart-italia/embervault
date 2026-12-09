import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'note_inline_text.dart';

/// Read-only rendering of note content: headings, bullets, checkboxes,
/// bold/italic and tappable `[[wikilinks]]`. Deliberately not a full
/// Markdown renderer (see ARCHITECTURE.md) — just enough for a GM to read
/// prepped notes at a glance.
class NotePreview extends StatelessWidget {
  const NotePreview({
    super.key,
    required this.content,
    required this.onWikilinkTap,
    this.campaignId,
    this.scrollable = true,
  });

  final String content;
  final ValueChanged<String> onWikilinkTap;
  final String? campaignId;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = content.split('\n');

    if (content.trim().isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.nothingHereYet,
          style: theme.textTheme.bodySmall,
        ),
      );
    }

    if (!scrollable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final line in lines) _buildLine(context, line, theme)],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final line in lines) _buildLine(context, line, theme)],
    );
  }

  Widget _buildLine(BuildContext context, String line, ThemeData theme) {
    if (line.trim().isEmpty) return const SizedBox(height: 12);

    if (line.startsWith('### ')) {
      return _paragraph(context, line.substring(4), theme.textTheme.titleSmall);
    }
    if (line.startsWith('## ')) {
      return _paragraph(
        context,
        line.substring(3),
        theme.textTheme.titleMedium,
      );
    }
    if (line.startsWith('# ')) {
      return _paragraph(context, line.substring(2), theme.textTheme.titleLarge);
    }

    final checkboxMatch = RegExp(r'^- \[( |x|X)\] (.*)$').firstMatch(line);
    if (checkboxMatch != null) {
      final checked = checkboxMatch.group(1)!.toLowerCase() == 'x';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              checked ? Icons.check_box : Icons.check_box_outline_blank,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _richText(
                context,
                checkboxMatch.group(2)!,
                theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    if (line.startsWith('- ')) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  ', style: theme.textTheme.bodyMedium),
            Expanded(
              child: _richText(
                context,
                line.substring(2),
                theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    return _paragraph(context, line, theme.textTheme.bodyMedium);
  }

  Widget _paragraph(BuildContext context, String text, TextStyle? style) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: _richText(context, text, style),
    );
  }

  Widget _richText(BuildContext context, String text, TextStyle? style) {
    return LayoutBuilder(
      builder: (context, constraints) => Text.rich(
        TextSpan(
          children: buildInlineSpans(
            context: context,
            text: text,
            baseStyle: style,
            onWikilinkTap: onWikilinkTap,
            campaignId: campaignId,
            maxLinkWidth: constraints.maxWidth,
          ),
        ),
      ),
    );
  }
}
