import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../core/core_providers.dart';
import '../../../core/window/app_window_manager.dart';
import '../../../core/window/window_size_preset.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/command_palette/command_palette.dart';
import '../../srd_import/srd_import_providers.dart';
import 'about_settings_card.dart';
import 'appearance_settings_card.dart';
import 'backups_settings_card.dart';
import 'locale_controller.dart';
import 'shortcuts_settings_card.dart';
import 'sync_settings_card.dart';
import '../../tools/presentation/tools_settings_card.dart';
import '../../../shared/hotkeys/app_shortcut_id.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: withShortcutHint(
              l10n.commandPaletteTooltip,
              AppShortcutId.commandPalette,
            ),
            onPressed: () => showCommandPalette(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.languageSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const _LanguageSettingsCard(),
          const SizedBox(height: 24),
          Text(
            l10n.appearanceTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const AppearanceSettingsCard(),
          const SizedBox(height: 24),
          Text(
            l10n.toolsSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const ToolsSettingsCard(),
          const SizedBox(height: 24),
          Text(
            l10n.windowSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (!AppWindowManager.isSupported)
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.windowNotSupported),
              ),
            )
          else
            const _WindowSettingsCard(),
          const SizedBox(height: 24),
          if (shortcutsSupported) ...[
            Text(
              l10n.shortcutsSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const ShortcutsSettingsCard(),
            const SizedBox(height: 24),
          ],
          Text(
            l10n.dataSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const _DataSettingsCard(),
          const _SrdCleanupCard(),
          const SizedBox(height: 24),
          Text(
            l10n.backupsSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const BackupsSettingsCard(),
          const SizedBox(height: 24),
          Text(
            l10n.syncSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const SyncSettingsCard(),
          const SizedBox(height: 24),
          const AboutSettingsCard(),
        ],
      ),
    );
  }
}

class _DataSettingsCard extends ConsumerStatefulWidget {
  const _DataSettingsCard();

  @override
  ConsumerState<_DataSettingsCard> createState() => _DataSettingsCardState();
}

class _DataSettingsCardState extends ConsumerState<_DataSettingsCard> {
  bool _isRefreshing = false;

  Future<void> _refreshSrdContent() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isRefreshing = true);

    try {
      await ref
          .read(srdImportServiceProvider)
          .forceReimport(ref.read(localSettingsStoreProvider));
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.srdContentRefreshed)),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.srdContentRefreshFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.refreshSrdContentSubtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: _isRefreshing ? null : _refreshSrdContent,
              icon: _isRefreshing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              label: Text(l10n.refreshSrdContentAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _SrdCleanupCard extends ConsumerStatefulWidget {
  const _SrdCleanupCard();

  @override
  ConsumerState<_SrdCleanupCard> createState() => _SrdCleanupCardState();
}

class _SrdCleanupCardState extends ConsumerState<_SrdCleanupCard> {
  bool _isCleaning = false;

  Future<void> _cleanup(int count) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final scheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.srdCleanupConfirmTitle),
        content: Text(l10n.srdCleanupConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: scheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.srdCleanupAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isCleaning = true);
    try {
      final removed = await ref
          .read(srdImportServiceProvider)
          .reconcileLegacyDuplicates();
      ref.invalidate(legacyDuplicatesProvider);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.srdCleanupDone(removed))),
        );
      }
    } finally {
      if (mounted) setState(() => _isCleaning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final duplicatesAsync = ref.watch(legacyDuplicatesProvider);

    return duplicatesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (duplicates) {
        if (duplicates.isEmpty) return const SizedBox.shrink();
        final count = duplicates.length;
        return AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.srdCleanupTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.srdCleanupSubtitle(count),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _isCleaning ? null : () => _cleanup(count),
                  icon: _isCleaning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cleaning_services_outlined),
                  label: Text(l10n.srdCleanupAction),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageSettingsCard extends ConsumerWidget {
  const _LanguageSettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeControllerProvider);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.languageSettingSubtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final locale in LocaleController.supportedLocales)
                  ChoiceChip(
                    label: Text(
                      nativeLanguageNames[locale.languageCode] ??
                          locale.languageCode,
                    ),
                    selected:
                        currentLocale?.languageCode == locale.languageCode,
                    onSelected: (_) => ref
                        .read(localeControllerProvider.notifier)
                        .setLocale(locale),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowSettingsCard extends ConsumerWidget {
  const _WindowSettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final windowManager = ref.read(appWindowManagerProvider);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.fullscreenWindowedLabel),
                FilledButton.tonal(
                  onPressed: windowManager.toggleFullscreen,
                  child: Text(
                    withShortcutHint(
                      l10n.toggleFullscreenButton,
                      AppShortcutId.toggleFullscreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.windowSizePresetLabel,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in WindowSizePreset.values)
                  if (preset != WindowSizePreset.custom)
                    OutlinedButton(
                      onPressed: () => windowManager.applyPreset(preset),
                      child: Text(_presetLabel(l10n, preset)),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _presetLabel(AppLocalizations l10n, WindowSizePreset preset) =>
      switch (preset) {
        WindowSizePreset.compact => l10n.presetCompact,
        WindowSizePreset.medium => l10n.presetMedium,
        WindowSizePreset.large => l10n.presetLarge,
        WindowSizePreset.ultrawide => l10n.presetUltrawide,
        WindowSizePreset.custom => l10n.presetCustom,
      };
}
