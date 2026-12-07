import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../shared/widgets/design_system.dart';
import '../../../core/backup/backup_service.dart';
import '../../../l10n/generated/app_localizations.dart';

class BackupsSettingsCard extends ConsumerStatefulWidget {
  const BackupsSettingsCard({super.key});

  @override
  ConsumerState<BackupsSettingsCard> createState() =>
      _BackupsSettingsCardState();
}

class _BackupsSettingsCardState extends ConsumerState<BackupsSettingsCard> {
  late Future<List<File>> _backups;
  bool _isWorking = false;

  @override
  void initState() {
    super.initState();
    _backups = ref.read(backupServiceProvider).listBackups();
  }

  void _refresh() {
    final backups = ref.read(backupServiceProvider).listBackups();
    setState(() {
      _backups = backups;
    });
  }

  Future<void> _backupNow() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isWorking = true);
    try {
      await ref.read(backupServiceProvider).backupNow();
      _refresh();
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupCreated)));
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _delete(File file) async {
    await ref.read(backupServiceProvider).deleteBackup(file);
    _refresh();
  }

  Future<void> _restore(File file) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.restoreConfirmTitle),
        content: Text(l10n.restoreConfirmContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.restoreAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(backupServiceProvider).stageRestore(file);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.restoreStagedTitle),
        content: Text(l10n.restoreStagedContent),
        actions: [
          FilledButton(
            onPressed: () => exit(0),
            child: Text(l10n.closeAppAction),
          ),
        ],
      ),
    );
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
            FilledButton.tonalIcon(
              onPressed: _isWorking ? null : _backupNow,
              icon: _isWorking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(l10n.backupNowAction),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<File>>(
              future: _backups,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    l10n.noBackupsYet,
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                }
                final backups = snapshot.data;
                if (backups == null) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(),
                  );
                }
                if (backups.isEmpty) {
                  return Text(
                    l10n.noBackupsYet,
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                }
                return Column(
                  children: [
                    for (final file in backups)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.history),
                        title: Text(_labelFor(file)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () => _restore(file),
                              child: Text(l10n.restoreAction),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: l10n.deleteBackupTooltip,
                              onPressed: () => _delete(file),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _labelFor(File file) {
    // Filenames are `embervault-yyyyMMdd-HHmmss.sqlite`.
    final stem = p.basenameWithoutExtension(file.path);
    final timestamp = stem.replaceFirst('embervault-', '');
    final match = RegExp(
      r'^(\d{4})(\d{2})(\d{2})-(\d{2})(\d{2})(\d{2})$',
    ).firstMatch(timestamp);
    if (match == null) return stem;
    final date = DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6)!),
    );
    return DateFormat.yMMMd().add_Hm().format(date);
  }
}
