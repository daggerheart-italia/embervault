import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Required attribution for the bundled Daggerheart SRD content (ADR-006,
/// Darrington Press Community Gaming License). Kept verbatim in English —
/// it's the license's required wording, not app UI copy, so it isn't run
/// through translation.
const String _attributionText =
    'This product includes materials from the Daggerheart System Reference '
    'Document, © Critical Role, LLC, under the terms of the Darrington '
    'Press Community Gaming License. More information at www.daggerheart.com.';

class LibraryAboutTab extends StatelessWidget {
  const LibraryAboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.aboutSrdTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Text(l10n.aboutSrdBody, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          AppCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_attributionText, style: theme.textTheme.bodySmall),
            ),
          ),
        ],
      ),
    );
  }
}
