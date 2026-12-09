import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/navigation/workspace_scope.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../features/entity_links/data/entity_link_providers.dart';
import '../../features/entity_links/domain/entity_link.dart';
import '../../features/entity_links/domain/entity_lookup.dart';
import '../../features/entity_links/presentation/entity_type_display.dart';

/// A read-only hover preview. Touch uses a modal sheet; merely previewing a
/// missing wikilink never creates a record. Delayed requests and overlays are
/// cancelled when the anchor scrolls, becomes offstage or is disposed.
class EntityPeek extends ConsumerStatefulWidget {
  const EntityPeek({
    super.key,
    this.type,
    this.id,
    this.resolve,
    required this.child,
  }) : assert((type != null && id != null) || resolve != null);
  final String? type, id;
  final Future<EntityRef?> Function()? resolve;
  final Widget child;
  @override
  ConsumerState<EntityPeek> createState() => _EntityPeekState();
}

class _EntityPeekState extends ConsumerState<EntityPeek> {
  Timer? _showTimer, _closeTimer;
  OverlayEntry? _entry;
  ScrollPosition? _scroll;
  bool _anchor = false, _popup = false;
  int _request = 0;
  Future<EntityRef?> _target() async {
    try {
      return widget.resolve != null
          ? await widget.resolve!()
          : EntityRef(widget.type!, widget.id!);
    } catch (_) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (_scroll != scroll) {
      _scroll?.removeListener(_hide);
      _scroll = scroll;
      _scroll?.addListener(_hide);
    }
    if (!TickerMode.valuesOf(context).enabled) _hide();
  }

  @override
  void didUpdateWidget(EntityPeek oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.id != oldWidget.id || widget.type != oldWidget.type) _hide();
  }

  void _hide() {
    _request++;
    _showTimer?.cancel();
    _closeTimer?.cancel();
    _entry?.remove();
    _entry = null;
    _popup = false;
  }

  void _leave() {
    _anchor = false;
    _showTimer?.cancel();
    _closeTimer?.cancel();
    _closeTimer = Timer(const Duration(milliseconds: 140), () {
      if (!_anchor && !_popup) _hide();
    });
  }

  void _enter() {
    _anchor = true;
    _closeTimer?.cancel();
    if (_entry != null) return;
    _showTimer?.cancel();
    _showTimer = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(_hover()),
    );
  }

  void _open(EntityRef target, EntityLookup data) {
    final route = entityTypeRoute(target.type, target.id, data.campaignId);
    _hide();
    if (mounted && route != null) {
      final router = GoRouter.of(context);
      if (router.state.uri.toString() != route) router.push(route);
    }
  }

  Future<void> _hover() async {
    final request = ++_request;
    final target = await _target();
    if (!mounted || request != _request || !_anchor || _entry != null) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    final bounds = overlay.context.findRenderObject()! as RenderBox;
    final anchor = context.findRenderObject()! as RenderBox;
    final origin = anchor.localToGlobal(Offset.zero, ancestor: bounds);
    final width = math.max(1.0, math.min(320.0, bounds.size.width - 24));
    final left = origin.dx
        .clamp(12.0, math.max(12.0, bounds.size.width - width - 12))
        .toDouble();
    final preferredTop = origin.dy + anchor.size.height + 8;
    final top =
        (preferredTop + 300 > bounds.size.height
                ? origin.dy - 308
                : preferredTop)
            .clamp(12.0, math.max(12.0, bounds.size.height - 312))
            .toDouble();
    final scope = WorkspacePaneScope.maybeOf(context);
    _entry = OverlayEntry(
      builder: (context) => Positioned(
        left: left,
        top: top,
        width: width,
        child: MouseRegion(
          onEnter: (_) {
            _popup = true;
            _closeTimer?.cancel();
          },
          onExit: (_) {
            _popup = false;
            _leave();
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.scale(
                scale: 0.96 + 0.04 * value,
                alignment: Alignment.topLeft,
                child: child,
              ),
            ),
            child: Material(
              elevation: 6,
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: SingleChildScrollView(
                  child: _PeekContent(
                    target: target,
                    onOpen: (data) {
                      if (target != null) _open(target, data);
                    },
                    onBeside: scope == null || target == null
                        ? null
                        : (data) {
                            final route = entityTypeRoute(
                              target.type,
                              target.id,
                              data.campaignId,
                            );
                            _hide();
                            if (route != null) {
                              scope.openBeside(route, data.name);
                            }
                          },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_entry!);
  }

  Future<void> _touch() async {
    _hide();
    final target = await _target();
    if (!mounted) return;
    final scope = WorkspacePaneScope.maybeOf(context);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
        ),
        child: SingleChildScrollView(
          child: _PeekContent(
            target: target,
            onOpen: (data) {
              Navigator.pop(sheetContext);
              if (target != null) _open(target, data);
            },
            onBeside: scope == null || target == null
                ? null
                : (data) {
                    final route = entityTypeRoute(
                      target.type,
                      target.id,
                      data.campaignId,
                    );
                    Navigator.pop(sheetContext);
                    if (route != null) scope.openBeside(route, data.name);
                  },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scroll?.removeListener(_hide);
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => _enter(),
    onExit: (_) => _leave(),
    child: GestureDetector(
      onLongPress: _touch,
      behavior: HitTestBehavior.translucent,
      child: widget.child,
    ),
  );
}

class _PeekContent extends ConsumerWidget {
  const _PeekContent({
    required this.target,
    required this.onOpen,
    this.onBeside,
  });
  final EntityRef? target;
  final ValueChanged<EntityLookup> onOpen;
  final ValueChanged<EntityLookup>? onBeside;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final target = this.target;
    if (target == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l.workspaceNotFound),
      );
    }
    final value = ref.watch(entityLookupProvider((target.type, target.id)));
    return value.when(
      loading: () => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l.loadingEllipsis),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l.workspaceNotFound),
      ),
      data: (data) {
        if (data == null) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.workspaceNotFound),
          );
        }
        final theme = Theme.of(context);
        final path = data.thumbnailPath;
        final localImage =
            path != null &&
            path.isNotEmpty &&
            !path.startsWith(r'\\') &&
            !path.startsWith('//') &&
            !RegExp(r'^[a-zA-Z]+://').hasMatch(path);
        final icon = Icon(
          entityTypeIcon(target.type),
          size: 32,
          color: theme.colorScheme.primary,
        );
        return Semantics(
          container: true,
          label: l.peekPreview,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: localImage
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(path),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => icon,
                              ),
                            )
                          : icon,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entityTypeLabel(l, target.type),
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            data.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  data.description.isEmpty
                      ? l.noDescription
                      : data.description.replaceAll(RegExp(r'[#*\[\]]'), ''),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => onOpen(data),
                      child: Text(l.peekOpen),
                    ),
                    if (onBeside != null)
                      OutlinedButton(
                        onPressed: () => onBeside!(data),
                        child: Text(l.workspaceOpenBeside),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
