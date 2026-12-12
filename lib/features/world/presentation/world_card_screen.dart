import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../domain/world_entry.dart';
import '../data/world_providers.dart';
import 'world_entries_screen.dart';
import 'world_card_body.dart';

class WorldCardScreen extends ConsumerWidget {
  const WorldCardScreen({
    super.key,
    required this.campaignId,
    required this.kind,
    required this.entryId,
  });
  final String campaignId, entryId;
  final WorldEntryKind kind;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .watch(worldEntryProvider(entryId))
        .when(
          loading: () =>
              AppScaffold(body: AppLoadingState(label: l10n.loadingEllipsis)),
          error: (error, _) => AppScaffold(body: Center(child: Text('$error'))),
          data: (value) {
            final entry =
                value != null &&
                    value.campaignId == campaignId &&
                    value.kind == kind
                ? value
                : null;
            return AppScaffold(
              appBar: AppBar(
                title: Text(entry?.name ?? kind.title(l10n)),
                actions: [
                  if (entry != null)
                    IconButton(
                      key: const Key('gmOnlyToggle'),
                      tooltip: entry.gmOnly
                          ? l10n.gmOnlyUnmark
                          : l10n.gmOnlyMark,
                      icon: Icon(
                        entry.gmOnly ? Icons.lock : Icons.lock_open_outlined,
                      ),
                      onPressed: () => ref
                          .read(worldEntryRepositoryProvider)
                          .setGmOnly(entry.id, !entry.gmOnly),
                    ),
                  if (entry != null)
                    IconButton(
                      tooltip: l10n.historyTitle,
                      icon: const Icon(Icons.history),
                      onPressed: () => context.push(
                        '/campaigns/$campaignId/history/${entry.entityType}/${entry.id}',
                      ),
                    ),
                  if (entry != null)
                    IconButton(
                      tooltip: l10n.edit,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => showWorldCardForm(
                        context,
                        campaignId,
                        kind,
                        entry: entry,
                      ),
                    ),
                ],
              ),
              body: entry == null
                  ? AppEmptyState(
                      icon: kind.icon,
                      title: l10n.workspaceNotFound,
                    )
                  : WorldCardBody(entry: entry),
            );
          },
        );
  }
}

Future<WorldEntry?> showWorldCardForm(
  BuildContext context,
  String campaignId,
  WorldEntryKind kind, {
  WorldEntry? entry,
}) => showDialog<WorldEntry>(
  context: context,
  builder: (_) =>
      _WorldCardForm(campaignId: campaignId, kind: kind, entry: entry),
);

class _WorldCardForm extends ConsumerStatefulWidget {
  const _WorldCardForm({
    required this.campaignId,
    required this.kind,
    this.entry,
  });
  final String campaignId;
  final WorldEntryKind kind;
  final WorldEntry? entry;
  @override
  ConsumerState<_WorldCardForm> createState() => _WorldCardFormState();
}

class _WorldCardFormState extends ConsumerState<_WorldCardForm> {
  late final _name = TextEditingController(text: widget.entry?.name);
  late final _description = TextEditingController(
    text: widget.entry?.description,
  );
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.kind.title(l10n)),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  autofocus: true,
                  maxLength: 200,
                  decoration: InputDecoration(labelText: l10n.nameLabel),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.nameRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: l10n.descriptionLabel),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  if (!_form.currentState!.validate()) return;
                  setState(() => _saving = true);
                  try {
                    final repository = ref.read(worldEntryRepositoryProvider);
                    final WorldEntry result;
                    if (widget.entry == null) {
                      result = await repository.create(
                        campaignId: widget.campaignId,
                        kind: widget.kind,
                        name: _name.text,
                        description: _description.text,
                      );
                    } else {
                      await repository.update(
                        widget.entry!.id,
                        name: _name.text,
                        description: _description.text,
                      );
                      result = WorldEntry(
                        id: widget.entry!.id,
                        campaignId: widget.campaignId,
                        kind: widget.kind,
                        name: _name.text.trim(),
                        description: _description.text,
                        properties: widget.entry!.properties,
                        blocks: widget.entry!.blocks,
                      );
                    }
                    if (context.mounted) Navigator.pop(context, result);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
