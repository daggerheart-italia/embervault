import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/command_palette/command_palette.dart';
import '../../data_portability/data/campaign_portability_providers.dart';
import '../../data_portability/domain/campaign_portability_exceptions.dart';
import '../../publishing/data/publishing_providers.dart';
import '../../tools/presentation/onboarding_gate.dart';
import '../data/campaign_providers.dart';
import '../domain/campaign.dart';
import 'active_campaign_controller.dart';
import 'campaign_card.dart';
import 'campaign_form_dialog.dart';
import '../../../shared/hotkeys/app_shortcut_id.dart';

class CampaignsListScreen extends ConsumerWidget {
  const CampaignsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final summariesAsync = ref.watch(campaignSummariesProvider);
    final activeCampaignId = ref.watch(activeCampaignControllerProvider);

    return OnboardingGate(
      child: AppScaffold(
        appBar: AppBar(
          title: Text(l10n.campaignsTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: withShortcutHint(
                l10n.commandPaletteTooltip,
                AppShortcutId.commandPalette,
              ),
              onPressed: () => showCommandPalette(context),
            ),
            IconButton(
              icon: const Icon(Icons.file_open_outlined),
              tooltip: l10n.importCampaignTooltip,
              onPressed: () => _importCampaign(context, ref),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: l10n.newCampaignTooltip,
              onPressed: () => showCampaignFormDialog(context),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: summariesAsync.when(
          loading: () => AppLoadingState(label: l10n.loadingEllipsis),
          error: (error, stackTrace) =>
              Center(child: Text(l10n.failedToLoadCampaigns(error.toString()))),
          data: (summaries) {
            if (summaries.isEmpty) {
              return _EmptyState(
                onCreate: () => showCampaignFormDialog(context),
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 420,
                mainAxisExtent:
                    184 + 64 * (MediaQuery.textScalerOf(context).scale(1) - 1),
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
              ),
              itemCount: summaries.length,
              itemBuilder: (context, index) {
                final summary = summaries[index];
                return FadeSlideIn(
                  index: index,
                  child: CampaignCard(
                    summary: summary,
                    isActive: summary.campaign.id == activeCampaignId,
                    onOpen: () => _open(context, ref, summary.campaign),
                    onEdit: () => showCampaignFormDialog(
                      context,
                      campaign: summary.campaign,
                    ),
                    onDelete: () =>
                        _confirmDelete(context, ref, summary.campaign),
                    onExport: () =>
                        _exportCampaign(context, ref, summary.campaign),
                    onPublishMarkdown: () =>
                        _publish(context, ref, summary.campaign, wiki: false),
                    onPublishWiki: () =>
                        _publish(context, ref, summary.campaign, wiki: true),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref, Campaign campaign) {
    ref.read(activeCampaignControllerProvider.notifier).setActive(campaign.id);
    context.go('/campaigns/${campaign.id}');
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Campaign campaign,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCampaignTitle),
        content: Text(l10n.deleteCampaignContent(campaign.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(campaignRepositoryProvider).delete(campaign.id);
    }
  }

  Future<void> _exportCampaign(
    BuildContext context,
    WidgetRef ref,
    Campaign campaign,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref
          .read(campaignPortabilityServiceProvider)
          .exportCampaign(campaign.id);
      final savedUri = await FilePicker.saveFile(
        dialogTitle: l10n.exportCampaignAction,
        fileName: '${campaign.name}.dhcampaign',
        darwinOptions: const DarwinOptions(saveExtensions: ['dhcampaign']),
        windowsOptions: const WindowsOptions(saveExtensions: ['dhcampaign']),
        linuxOptions: const LinuxOptions(saveExtensions: ['dhcampaign']),
        bytes: bytes,
      );
      if (savedUri == null) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportCampaignSuccess)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportCampaignFailed)),
      );
    }
  }

  Future<void> _publish(
    BuildContext context,
    WidgetRef ref,
    Campaign campaign, {
    required bool wiki,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final labels = (
        lang: l10n.localeName,
        notes: l10n.notesTitle,
        npcs: l10n.npcsTitle,
        places: l10n.placesTitle,
        factions: l10n.factionsTitle,
        all: l10n.publishAll,
        search: l10n.publishSearch,
      );
      final service = ref.read(publishingServiceProvider);
      final bytes = wiki
          ? await service.exportHtmlWiki(campaign.id, labels)
          : await service.exportMarkdown(campaign.id, labels);
      final saved = await FilePicker.saveFile(
        dialogTitle: wiki ? l10n.exportWikiAction : l10n.exportMarkdownAction,
        fileName: '${campaign.name}-${wiki ? 'wiki' : 'markdown'}.zip',
        darwinOptions: const DarwinOptions(saveExtensions: ['zip']),
        windowsOptions: const WindowsOptions(saveExtensions: ['zip']),
        linuxOptions: const LinuxOptions(saveExtensions: ['zip']),
        bytes: bytes,
      );
      if (saved == null) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.publishSuccess)));
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportCampaignFailed)),
      );
    }
  }

  Future<void> _importCampaign(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final files = await FilePicker.pickFiles(
      dialogTitle: l10n.importCampaignTooltip,
      type: FileType.custom,
      allowedExtensions: ['dhcampaign'],
    );
    if (files.isEmpty) return;
    final path = files.first.path;
    if (path == null) return;

    try {
      final bytes = await File(path).readAsBytes();
      final imported = await ref
          .read(campaignPortabilityServiceProvider)
          .importCampaign(bytes);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.importCampaignSuccess(imported.campaignName)),
        ),
      );
    } on CampaignAlreadyExistsException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.importCampaignAlreadyExists(e.campaignName)),
        ),
      );
    } on UnsupportedCampaignFormatException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.importCampaignUnsupportedFormat)),
      );
    } on InvalidCampaignFileException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.importCampaignInvalidFile)),
      );
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppEmptyState(
      icon: Icons.auto_stories_outlined,
      title: l10n.noCampaignsYetTitle,
      message: l10n.noCampaignsYetSubtitle,
      action: FilledButton.icon(
        onPressed: onCreate,
        icon: const Icon(Icons.add),
        label: Text(l10n.newCampaignTooltip),
      ),
    );
  }
}
