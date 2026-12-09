import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../global_search/data/global_search_providers.dart';
import '../../global_search/domain/search_result.dart';
import 'entity_type_display.dart';

String entityTypeOfSearchResult(SearchResultType type) => switch (type) {
  SearchResultType.campaign => EntityTypes.campaign,
  SearchResultType.note => EntityTypes.note,
  SearchResultType.character => EntityTypes.character,
  SearchResultType.encounter => EntityTypes.encounter,
  SearchResultType.adversary => EntityTypes.adversary,
  SearchResultType.environment => EntityTypes.environment,
  SearchResultType.npc => EntityTypes.npc,
  SearchResultType.location => EntityTypes.location,
  SearchResultType.faction => EntityTypes.faction,
  SearchResultType.srdReference => EntityTypes.srdReference,
};

/// Generic "search this campaign's entities and pick one" dialog — the
/// shared search UI behind both the "Link to..." picker
/// (`entity_link_picker_dialog.dart`) and the Story Canvas's "Add entity"
/// action. [onSelected] decides what picking a result actually does; this
/// widget only owns the search box/debounce/results list.
Future<void> showEntityPickerDialog(
  BuildContext context, {
  required String campaignId,
  required String title,
  required Future<void> Function(WidgetRef ref, SearchResult result) onSelected,
  String? excludeType,
  String? excludeId,
}) {
  return showDialog(
    context: context,
    builder: (context) => _EntityPickerDialog(
      campaignId: campaignId,
      title: title,
      onSelected: onSelected,
      excludeType: excludeType,
      excludeId: excludeId,
    ),
  );
}

class _EntityPickerDialog extends ConsumerStatefulWidget {
  const _EntityPickerDialog({
    required this.campaignId,
    required this.title,
    required this.onSelected,
    this.excludeType,
    this.excludeId,
  });

  final String campaignId;
  final String title;
  final Future<void> Function(WidgetRef ref, SearchResult result) onSelected;
  final String? excludeType;
  final String? excludeId;

  @override
  ConsumerState<_EntityPickerDialog> createState() =>
      _EntityPickerDialogState();
}

class _EntityPickerDialogState extends ConsumerState<_EntityPickerDialog> {
  Timer? _debounce;
  String _query = '';
  List<SearchResult> _results = const [];
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    final query = value.trim();
    setState(() => _query = query);
    _debounce?.cancel();
    if (query.isEmpty) {
      setState(() => _results = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      setState(() => _isSearching = true);
      final results = await ref
          .read(globalSearchRepositoryProvider)
          .search(query, campaignId: widget.campaignId);
      if (!mounted) return;
      setState(() {
        _results = results
            .where(
              (r) =>
                  !(entityTypeOfSearchResult(r.type) == widget.excludeType &&
                      r.id == widget.excludeId),
            )
            .toList();
        _isSearching = false;
      });
    });
  }

  Future<void> _select(SearchResult result) async {
    await widget.onSelected(ref, result);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchToLinkHint,
                isDense: true,
              ),
              onChanged: _onChanged,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _query.isEmpty
                  ? Center(child: Text(l10n.typeToSearchHint))
                  : _results.isEmpty && !_isSearching
                  ? Center(child: Text(l10n.noCommandResults))
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final result = _results[index];
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            entityTypeIcon(
                              entityTypeOfSearchResult(result.type),
                            ),
                          ),
                          title: Text(result.title),
                          subtitle: result.subtitle.isEmpty
                              ? null
                              : Text(
                                  entitySearchSubtitle(
                                    l10n,
                                    result.type.name,
                                    result.subtitle,
                                  ),
                                ),
                          onTap: () => _select(result),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
