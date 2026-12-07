import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'srd_field_labels.dart';

/// Generic renderer for a raw SRD JSON entry: no per-category widgets (see
/// ADR-006) — just a reasonable key/value + nested-list rendering that
/// works across every bundled category, with field labels translated via
/// [srdFieldLabel].
class SrdReferenceDetail extends StatelessWidget {
  const SrdReferenceDetail({super.key, required this.data});

  final Map<String, dynamic> data;

  static const _skipKeys = {'name', 'icon', 'vtt', 'id', 'void', 'original'};

  /// Rendered as a leading paragraph with no label, like a book would —
  /// not as "Description: ...".
  static const _unlabeledTextKeys = {'description', 'text', 'note', 'extras'};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final namedTextPairs = _findNamedTextPairs();
    final pairedKeys = namedTextPairs
        .expand((p) => [p.nameKey, p.textKey])
        .toSet();

    final unlabeled = <MapEntry<String, dynamic>>[];
    final labeled = <MapEntry<String, dynamic>>[];
    for (final entry in data.entries) {
      if (_skipKeys.contains(entry.key) ||
          entry.key.endsWith('_icon') ||
          pairedKeys.contains(entry.key)) {
        continue;
      }
      if (_unlabeledTextKeys.contains(entry.key)) {
        unlabeled.add(entry);
      } else {
        labeled.add(entry);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in unlabeled)
          if (entry.value is String && (entry.value as String).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${entry.value}', style: theme.textTheme.bodyMedium),
            ),
        for (final pair in namedTextPairs)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${data[pair.nameKey]}',
                  style: theme.textTheme.labelLarge,
                ),
                Text('${data[pair.textKey]}', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        for (final entry in labeled)
          ..._buildField(l10n, theme, entry.key, entry.value),
      ],
    );
  }

  /// Finds sibling `{base}_name` / `{base}_text` keys (e.g.
  /// `hope_feat_name`/`hope_feat_text`, `feat_name`/`feat_text`) and renders
  /// them as one titled block instead of two separate labeled lines.
  List<_NamedTextPair> _findNamedTextPairs() {
    final pairs = <_NamedTextPair>[];
    for (final key in data.keys) {
      if (!key.endsWith('_name')) continue;
      final base = key.substring(0, key.length - '_name'.length);
      final textKey = '${base}_text';
      if (data.containsKey(textKey) &&
          data[key] is String &&
          data[textKey] is String) {
        pairs.add(_NamedTextPair(nameKey: key, textKey: textKey));
      }
    }
    return pairs;
  }

  List<Widget> _buildField(
    AppLocalizations l10n,
    ThemeData theme,
    String key,
    dynamic value,
  ) {
    final label = srdFieldLabel(l10n, key);

    if (value == null || (value is String && value.isEmpty)) return const [];

    if (value is String || value is num || value is bool) {
      return [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$label: ', style: theme.textTheme.labelLarge),
                TextSpan(text: '$value', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ];
    }

    if (value is List) {
      if (value.isEmpty) return const [];
      return [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              for (final item in value) ..._buildListItem(theme, item),
            ],
          ),
        ),
      ];
    }

    if (value is Map<String, dynamic>) {
      return [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              for (final entry in value.entries)
                if (entry.value is List)
                  Text(
                    '${srdFieldLabel(l10n, entry.key)}: ${(entry.value as List).join(', ')}',
                    style: theme.textTheme.bodySmall,
                  )
                else
                  Text(
                    '${srdFieldLabel(l10n, entry.key)}: ${entry.value}',
                    style: theme.textTheme.bodySmall,
                  ),
            ],
          ),
        ),
      ];
    }

    return const [];
  }

  List<Widget> _buildListItem(ThemeData theme, dynamic item) {
    if (item is Map<String, dynamic>) {
      final name = item['name'] as String?;
      final text = item['text'] as String? ?? item['description'] as String?;
      if (name != null) {
        return [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.labelLarge),
                if (text != null) Text(text, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ];
      }
      if (item.containsKey('question')) {
        return [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '• ${item['question']}',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ];
      }
    }
    return [Text('• $item', style: theme.textTheme.bodySmall)];
  }
}

class _NamedTextPair {
  const _NamedTextPair({required this.nameKey, required this.textKey});

  final String nameKey;
  final String textKey;
}
