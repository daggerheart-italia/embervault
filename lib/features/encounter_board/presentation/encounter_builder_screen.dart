import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../adversaries/data/adversary_providers.dart';
import '../../adversaries/domain/adversary.dart';
import '../../environments/data/environment_providers.dart';
import '../data/encounter_board_providers.dart';
import '../data/encounter_composer_providers.dart';
import '../domain/battle_points.dart';
import '../domain/encounter_board_repository.dart';

// Source classifications must never be inferred from translated role labels.
final builderSourceCatalogProvider = StreamProvider.autoDispose
    .family<List<Adversary>, String>((ref, campaignId) => ref
        .watch(adversaryRepositoryProvider)
        .watchLibraryForCampaign(campaignId, locale: 'en'));

class EncounterBuilderScreen extends ConsumerStatefulWidget {
  const EncounterBuilderScreen({super.key, required this.campaignId, this.draftId});
  final String campaignId;
  final String? draftId;

  @override
  ConsumerState<EncounterBuilderScreen> createState() => _BuilderState();
}

class _BuilderState extends ConsumerState<EncounterBuilderScreen> {
  final _form = GlobalKey<FormState>();
  BattlePlan _plan = BattlePlan(pcCount: 4, tier: 1);
  late final EncounterBoardRepository _repository;
  late final String _draftId;
  Future<void> _writes = Future.value();
  Timer? _debounce;
  bool _loading = true, _failedLoad = false, _busy = false, _dirty = false;
  bool _error = false, _leaving = false;
  String _search = '', _role = '', _source = '';
  int? _tier;
  bool? _wideLayout;
  final Set<String> _invalidFields = {};

  void _fieldValid(String key, bool valid) {
    setState(() { if (valid) { _invalidFields.remove(key); } else { _invalidFields.add(key); } });
  }

  AppLocalizations get l => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(encounterBoardRepositoryProvider);
    _draftId = widget.draftId ?? const Uuid().v4();
    _load();
  }

  Future<void> _load() async {
    try {
      if (widget.draftId != null) {
        final draft = await _repository.getDraft(_draftId);
        if (draft == null || draft.campaignId != widget.campaignId ||
            draft.committedEncounterId != null) {
          throw const FormatException();
        }
        _plan = BattlePlan.fromJson(draft.payload);
      }
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) setState(() { _loading = false; _failedLoad = true; });
    }
  }

  void _change(BattlePlan plan) {
    setState(() { _plan = plan; _dirty = true; _error = false; });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(_save().catchError((Object _) {}));
    });
  }

  Future<void> _save() {
    _debounce?.cancel();
    final savedPlan = _plan;
    final snapshot = savedPlan.toJson();
    // Capture dependencies before awaiting; queued writes remain safe on disposal.
    final campaignId = widget.campaignId;
    final next = _writes.catchError((Object _) {}).then((_) async {
      await _repository.saveDraft(id: _draftId, campaignId: campaignId, payload: snapshot);
      if (mounted && identical(savedPlan, _plan)) {
        setState(() { _dirty = false; _error = false; });
      }
    });
    _writes = next;
    return next.catchError((Object error, StackTrace stack) {
      if (mounted) setState(() => _error = true);
      Error.throwWithStackTrace(error, stack);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (!_loading && !_failedLoad && _dirty && !_busy) {
      unawaited(_save().catchError((Object _) {}));
    }
    super.dispose();
  }

  Future<void> _leave() async {
    if (_leaving || _busy) return;
    // A resumed draft has not been read yet: never overwrite it with defaults.
    if (_loading) { context.pop(); return; }
    setState(() => _leaving = true);
    try {
      if (!_failedLoad) await _save();
      if (mounted) {
        setState(() {});
        WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) context.pop(); });
      }
    } catch (_) { /* Error is displayed with a retry action. */ }
    if (_error && mounted) setState(() => _leaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(adversaryLibraryProvider(widget.campaignId));
    final sources = ref.watch(builderSourceCatalogProvider(widget.campaignId));
    return PopScope(
      canPop: _failedLoad || (_leaving && !_dirty) || (!_dirty && !_busy),
      onPopInvokedWithResult: (didPop, _) { if (!didPop) unawaited(_leave()); },
      child: Scaffold(
        appBar: AppBar(title: Text(l.builderTitle), leading: BackButton(onPressed: _leave)),
        body: _loading ? const Center(child: CircularProgressIndicator()) : _failedLoad
          ? Center(child: Text(l.builderDraftError))
          : AbsorbPointer(absorbing: _busy || _leaving, child: Form(key: _form, child: Column(children: [
              if (_error) MaterialBanner(content: Text(l.builderError), actions: [
                TextButton(onPressed: _busy ? null : () => unawaited(_save().catchError((Object _) {})), child: Text(l.builderRetry)),
              ]),
              Expanded(child: LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth >= 1000 && MediaQuery.textScalerOf(context).scale(14) < 22;
                // Reconstructed controls restore their last valid draft values.
                if (_wideLayout != null && _wideLayout != wide && _invalidFields.isNotEmpty) {
                  _invalidFields.clear();
                  WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) setState(() {}); });
                }
                _wideLayout = wide;
                final catalogWidget = catalog.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(child: Text(l.builderError)),
                  data: (items) => sources.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, _) => Center(child: Text(l.builderError)),
                    data: (originals) => _catalog(items, {for (final a in originals) a.id: a}),
                  ),
                );
                final deck = _deck();
                return wide
                  ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: catalogWidget), const VerticalDivider(), Expanded(child: deck)])
                  : DefaultTabController(length: 2, child: Column(children: [
                      TabBar(tabs: [Tab(text: l.builderCatalog), Tab(text: l.builderDeck)]),
                      Expanded(child: TabBarView(children: [catalogWidget, deck])),
                    ]));
              })),
              SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(12), child: Wrap(
                spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(onPressed: () => showModalBottomSheet<void>(context: context,
                    isScrollControlled: true, builder: (context) => SafeArea(child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24), child: _summary()))),
                    child: Text('${l.builderSpent}: ${_plan.calculate().spent} · ${l.builderRemaining}: ${_plan.calculate().remaining}')),
                  Text(_dirty ? l.builderSaving : l.builderSaved),
                  FilledButton(onPressed: _busy || _invalidFields.isNotEmpty || !_plan.calculate().canCompose ? null : _create,
                    child: Text(l.builderCreate)),
                ],
              ))),
            ]))),
      ),
    );
  }

  Widget _catalog(List<Adversary> items, Map<String, Adversary> originals) {
    final roles = items.map((a) => a.role).toSet().toList()..sort();
    final books = items.map((a) => a.sourceBook).toSet().toList()..sort();
    final effectiveRole = roles.contains(_role) ? _role : '';
    final effectiveSource = books.contains(_source) ? _source : '';
    final matches = items.where((a) =>
      '${a.name} ${a.description}'.toLowerCase().contains(_search.toLowerCase()) &&
      (effectiveRole.isEmpty || a.role == effectiveRole) && (_tier == null || a.tier == _tier) &&
      (effectiveSource.isEmpty || a.sourceBook == effectiveSource)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.builderCatalog, style: Theme.of(context).textTheme.titleLarge),
      TextField(decoration: InputDecoration(labelText: l.builderSearch, prefixIcon: const Icon(Icons.search)),
        onChanged: (value) => setState(() => _search = value)),
      _select<String>(l.builderAllRoles, effectiveRole,
        {'': l.builderAllRoles, for (final role in roles) role: role},
        (value) => setState(() => _role = value)),
      _select<int>(l.builderAllTiers, _tier ?? 0, {0: l.builderAllTiers, for (var i = 1; i <= 4; i++) i: '$i'},
        (value) => setState(() => _tier = value == 0 ? null : value)),
      _select<String>(l.builderAllSources, effectiveSource,
        {'': l.builderAllSources, for (final book in books) book: book},
        (value) => setState(() => _source = value)),
      if (matches.isEmpty) Text(l.builderNoResults),
      for (final a in matches) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(a.name, style: Theme.of(context).textTheme.titleMedium),
          Text('${a.role} · ${a.tier} · ${a.sourceBook}'),
          ExpansionTile(title: Text(l.builderPreview), children: [
            Padding(padding: const EdgeInsets.all(12), child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(a.description),
                Text('${l.difficultyLabel}: ${a.difficulty} · ${l.thresholdsLabel}: ${a.thresholds}'),
                Text('${l.hpMaxLabel}: ${a.hpMax} · ${l.stressMaxLabel}: ${a.stressMax}'),
                Text('${l.attackLabel}: ${a.attackName} ${a.attackModifier} · ${a.attackRange} · ${a.damage}'),
                Text('${l.motivesAndTacticsLabel}: ${a.motivesAndTactics}'),
                if (a.experience.isNotEmpty) Text(a.experience),
                for (final feat in a.feats) Padding(padding: const EdgeInsets.only(top: 8),
                  child: Text('${feat.name}\n${feat.text}')),
              ],
            )),
          ]),
          TextButton.icon(icon: const Icon(Icons.add), label: Text(l.builderAdd),
            onPressed: _busy || !originals.containsKey(a.id) || _plan.lines.length >= maxBattleLines ||
              _plan.lines.fold<int>(0, (n, line) => n + line.quantity) >= maxBattleQuantity ? null : () {
              final original = originals[a.id]!;
              _change(_plan.copyWith(lines: [..._plan.lines, BattleLine(
                id: const Uuid().v4(), adversaryId: a.id, displayName: a.name,
                sourceRole: original.role, sourceBook: original.sourceBook,
                role: BattleRole.fromSource(original.role), tier: original.tier,
              )]));
            }),
        ],
      ))),
    ]);
  }

  Widget _deck() => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    Text(l.builderDeck, style: Theme.of(context).textTheme.titleLarge),
    TextFormField(initialValue: _plan.name, maxLength: 200,
      decoration: InputDecoration(labelText: l.builderName),
      validator: (value) => value == null || value.trim().isEmpty ? l.builderName : null,
      onChanged: (value) => _change(_plan.copyWith(name: value))),
    _integer(l.builderPcCount, _plan.pcCount, 1, maxBattlePcCount,
      (value) => _change(_plan.copyWith(pcCount: value))),
    _select<int>(l.builderTier, _plan.tier, {for (var i = 1; i <= 4; i++) i: '$i'},
      (value) => _change(_plan.copyWith(tier: value))),
    ref.watch(environmentLibraryProvider(widget.campaignId)).when(
      loading: () => const LinearProgressIndicator(), error: (_, _) => Text(l.builderError),
      data: (items) => _select<String>(l.builderEnvironment,
        items.any((e) => e.id == _plan.environmentId) ? _plan.environmentId! : '',
        {'': l.builderNoEnvironment, for (final e in items) e.id: e.name},
        (value) => _change(_plan.copyWith(environmentId: value.isEmpty ? null : value, clearEnvironment: value.isEmpty)))),
    _select<BattleDifficulty>(l.builderDifficulty, _plan.difficulty, {
      BattleDifficulty.normal: l.builderNormal, BattleDifficulty.easier: l.builderEasier,
      BattleDifficulty.harder: l.builderHarder,
    }, (value) => _change(_plan.copyWith(difficulty: value))),
    _select<BattleDamageBoost>(l.builderDamage, _plan.damageBoost, {
      BattleDamageBoost.none: l.builderNoDamage, BattleDamageBoost.d4: l.builderDamageD4,
      BattleDamageBoost.static2: l.builderDamage2,
    }, (value) => _change(_plan.copyWith(damageBoost: value))),
    Text(l.builderDamageHelp),
    _ManualAdjustment(plan: _plan, onChanged: _change, onValid: (valid) => _fieldValid('adjustment', valid)),
    if (_plan.lines.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(l.builderEmpty)),
    for (final line in _plan.lines) _LineEditor(key: ValueKey(line.id), line: line, pcCount: _plan.pcCount,
      maxQuantity: maxBattleQuantity - _plan.lines.where((a) => a.id != line.id).fold<int>(0, (n, a) => n + a.quantity),
      onValid: (valid) => _fieldValid(line.id, valid),
      onRemove: () { _invalidFields.remove(line.id); _change(_plan.copyWith(lines: _plan.lines.where((a) => a.id != line.id).toList())); },
      onChanged: (updated) => _change(_plan.copyWith(lines: [for (final current in _plan.lines) current.id == line.id ? updated : current]))),
    const Divider(), _summary(),
  ]));

  Widget _summary() {
    final budget = _plan.calculate();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Text(l.builderSummary, style: Theme.of(context).textTheme.titleLarge),
      Text('${l.builderBase}: ${budget.base}'),
      for (final adjustment in budget.adjustments) Text('${_adjustmentLabel(adjustment.kind)}: ${adjustment.amount > 0 ? '+' : ''}${adjustment.amount}${adjustment.reason.isEmpty ? '' : ' (${adjustment.reason})'}'),
      Text('${l.builderBudget}: ${budget.adjustedBudget}'),
      Text('${l.builderSpent}: ${budget.spent}'),
      Text('${l.builderRemaining}: ${budget.remaining}'),
      if (!budget.isComplete) Text(l.builderIncomplete),
      if (budget.tierMismatchLineIds.isNotEmpty) Text(l.builderTierAdvice),
    ]);
  }

  String _adjustmentLabel(BattleAdjustmentKind kind) => switch (kind) {
    BattleAdjustmentKind.easier => l.builderEasier,
    BattleAdjustmentKind.damageBoost => l.builderDamage,
    BattleAdjustmentKind.multipleSolos => l.builderSoloAdjustment,
    BattleAdjustmentKind.lowerTier => l.builderLowerAdjustment,
    BattleAdjustmentKind.noHeavyRoles => l.builderHeavyAdjustment,
    BattleAdjustmentKind.harder => l.builderHarder,
    BattleAdjustmentKind.manual => l.builderManualLabel,
  };

  Future<void> _create() async {
    if (_busy || _invalidFields.isNotEmpty || !(_form.currentState?.validate() ?? false)) return;
    // Capture service while the consumer is alive, before any dialogs or writes.
    final composer = ref.read(encounterComposerProvider);
    final campaignId = widget.campaignId;
    setState(() => _busy = true);
    try {
      final over = _plan.calculate().overBudget;
      if (over) {
        final accepted = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
          title: Text(l.builderOverTitle), content: Text(l.builderOverBody), actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.builderCancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.builderConfirm)),
          ],
        ));
        if (accepted != true || !mounted) return;
      }
      await _save();
      final result = await composer.compose(campaignId: campaignId, draftId: _draftId, allowOverBudget: over);
      if (mounted) context.go('/campaigns/$campaignId/encounters/${result.encounterId}/board');
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _integer(String label, int value, int min, int max, ValueChanged<int> changed) =>
    TextFormField(initialValue: '$value', keyboardType: const TextInputType.numberWithOptions(signed: true),
      decoration: InputDecoration(labelText: label), validator: (text) {
        final number = int.tryParse(text ?? '');
        return number == null || number < min || number > max ? l.builderInvalid : null;
      }, onChanged: (text) { final number = int.tryParse(text);
        final valid = number != null && number >= min && number <= max;
        _fieldValid(label, valid); if (valid) changed(number);
      });
}

Widget _select<T>(String label, T value, Map<T, String> options, ValueChanged<T> changed) =>
  Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: DropdownButtonFormField<T>(
    initialValue: value, isExpanded: true, decoration: InputDecoration(labelText: label),
    items: [for (final entry in options.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value, overflow: TextOverflow.ellipsis))],
    onChanged: (value) { if (value != null) changed(value); }));

String _roleLabel(AppLocalizations l, BattleRole role) => switch (role) {
  BattleRole.minion => l.builderRoleMinion, BattleRole.social => l.builderRoleSocial,
  BattleRole.support => l.builderRoleSupport, BattleRole.horde => l.builderRoleHorde,
  BattleRole.ranged => l.builderRoleRanged, BattleRole.skulk => l.builderRoleSkulk,
  BattleRole.standard => l.builderRoleStandard, BattleRole.leader => l.builderRoleLeader,
  BattleRole.bruiser => l.builderRoleBruiser, BattleRole.solo => l.builderRoleSolo,
  BattleRole.unknown => l.builderUnknown,
};

class _LineEditor extends StatefulWidget {
  const _LineEditor({super.key, required this.line, required this.pcCount, required this.maxQuantity, required this.onChanged, required this.onRemove, required this.onValid});
  final BattleLine line;
  final int pcCount;
  final int maxQuantity;
  final ValueChanged<BattleLine> onChanged;
  final VoidCallback onRemove;
  final ValueChanged<bool> onValid;
  @override
  State<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends State<_LineEditor> {
  late String _reason = widget.line.manualCostReason;
  late String _cost = widget.line.manualUnitCost?.toString() ?? '';
  late String _quantity = '${widget.line.quantity}';

  bool get _quantityValid {
    final n = int.tryParse(_quantity);
    return n != null && n >= 1 && n <= widget.maxQuantity;
  }

  bool get _manualValid {
    final n = int.tryParse(_cost);
    return _cost.isEmpty || (n != null && n >= 0 && n <= maxBattleManualCost && _reason.trim().isNotEmpty);
  }

  void _manual() {
    final cost = _cost.isEmpty ? null : int.tryParse(_cost);
    widget.onValid(_quantityValid && _manualValid);
    if (_cost.isNotEmpty && (cost == null || cost < 0 || cost > maxBattleManualCost || _reason.trim().isEmpty)) return;
    widget.onChanged(widget.line.copyWith(manualUnitCost: cost, clearManualCost: cost == null, manualCostReason: _reason));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final line = widget.line;
    return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: Text(line.displayName, style: Theme.of(context).textTheme.titleMedium)),
        IconButton(onPressed: widget.onRemove, tooltip: l.builderRemove, icon: const Icon(Icons.close))]),
      Text('${l.builderSourceRole}: ${line.sourceRole} · ${l.builderSource}: ${line.sourceBook}'),
      TextFormField(initialValue: line.customName ?? '', maxLength: 200,
        decoration: InputDecoration(labelText: l.builderCustomName),
        onChanged: (value) => widget.onChanged(line.copyWith(customName: value))),
      TextFormField(initialValue: '${line.quantity}', keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: l.builderQuantity), validator: (value) {
          final n = int.tryParse(value ?? '');
          return n == null || n < 1 || n > widget.maxQuantity ? l.builderInvalid : null;
        }, onChanged: (value) { _quantity = value;
          widget.onValid(_quantityValid && _manualValid);
          final n = int.tryParse(value); if (_quantityValid) widget.onChanged(line.copyWith(quantity: n!)); }),
      if (BattleRole.fromSource(line.sourceRole) == BattleRole.unknown)
        _select<BattleRole>(l.builderRole, line.role, {for (final role in BattleRole.values) role: _roleLabel(l, role)},
          (role) => widget.onChanged(line.copyWith(role: role))),
      if (line.role == BattleRole.minion) Text(l.builderMinionHelp),
      TextFormField(initialValue: _reason, maxLength: 500, decoration: InputDecoration(labelText: l.builderCostReason),
        validator: (value) => _cost.isNotEmpty && (value ?? '').trim().isEmpty ? l.builderCostReason : null,
        onChanged: (value) { _reason = value; _manual(); }),
      TextFormField(initialValue: _cost, keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: l.builderManualCost), validator: (value) {
          if (value == null || value.isEmpty) return null;
          final n = int.tryParse(value); return n == null || n < 0 || n > maxBattleManualCost ? l.builderInvalid : null;
        }, onChanged: (value) { _cost = value; _manual(); }),
      Text(l.builderManualHelp),
      Text('${l.builderSpent}: ${line.costForPcCount(widget.pcCount) ?? l.builderUnknown}'),
    ])));
  }
}

class _ManualAdjustment extends StatefulWidget {
  const _ManualAdjustment({required this.plan, required this.onChanged, required this.onValid});
  final BattlePlan plan;
  final ValueChanged<BattlePlan> onChanged;
  final ValueChanged<bool> onValid;
  @override
  State<_ManualAdjustment> createState() => _ManualAdjustmentState();
}

class _ManualAdjustmentState extends State<_ManualAdjustment> {
  late String _reason = widget.plan.manualReason;
  late String _amount = '${widget.plan.manualAdjustment}';
  void _update() {
    final value = int.tryParse(_amount);
    final valid = value != null && value.abs() <= maxBattleManualAdjustment && (value == 0 || _reason.trim().isNotEmpty);
    widget.onValid(valid);
    if (!valid) return;
    widget.onChanged(widget.plan.copyWith(manualAdjustment: value, manualReason: _reason));
  }
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(children: [
      TextFormField(initialValue: _reason, maxLength: 500,
        decoration: InputDecoration(labelText: l.builderAdjustmentReason),
        validator: (value) => int.tryParse(_amount) != 0 && (value ?? '').trim().isEmpty ? l.builderAdjustmentReason : null,
        onChanged: (value) { _reason = value; _update(); }),
      TextFormField(initialValue: _amount, keyboardType: const TextInputType.numberWithOptions(signed: true),
        decoration: InputDecoration(labelText: l.builderManualAdjustment), validator: (value) {
          final n = int.tryParse(value ?? ''); return n == null || n.abs() > maxBattleManualAdjustment ? l.builderInvalid : null;
        }, onChanged: (value) { _amount = value; _update(); }),
    ]);
  }
}
