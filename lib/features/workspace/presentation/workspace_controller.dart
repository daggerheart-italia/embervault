import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/core_providers.dart';
import '../domain/workspace_layout.dart';

final workspaceControllerProvider = NotifierProvider.autoDispose
    .family<WorkspaceController, WorkspaceLayout, String>(
      WorkspaceController.new,
    );

class WorkspaceController extends Notifier<WorkspaceLayout> {
  WorkspaceController(this.campaignId);
  final String campaignId;
  String get settingsKey => 'workspace.v1.$campaignId';
  @override
  WorkspaceLayout build() => WorkspaceLayout.restore(
    campaignId,
    ref.watch(localSettingsStoreProvider).get<Object>(settingsKey),
  );
  Future<void> save() =>
      ref.read(localSettingsStoreProvider).set(settingsKey, state.toJson());
  Future<void> _commit(WorkspaceLayout value) {
    state = value;
    return save();
  }

  Future<void> open(
    String location,
    String label, {
    bool beside = false,
  }) async {
    if (!WorkspaceLayout.acceptsLocation(campaignId, location)) {
      throw ArgumentError.value(location);
    }
    final tabs = [...state.tabs];
    final existing = tabs.where((tab) => tab.location == location);
    WorkspaceTab tab;
    if (existing.isEmpty) {
      if (tabs.length >= 32) throw StateError('Too many workspace tabs');
      tab = WorkspaceTab(
        id: const Uuid().v4(),
        location: location,
        label: label,
      );
      tabs.add(tab);
    } else {
      tab = existing.first;
    }
    final panels = [...state.panels];
    var active = panels.indexOf(tab.id);
    if (active == -1) {
      if (beside && panels.length < 3) {
        panels.add(tab.id);
        active = panels.length - 1;
      } else {
        active = beside
            ? (state.activePanel + 1) % panels.length
            : state.activePanel;
        panels[active] = tab.id;
      }
    }
    final fractions = panels.length == state.fractions.length
        ? state.fractions
        : List.filled(panels.length, 1.0 / panels.length);
    await _commit(
      state.copyWith(
        tabs: tabs,
        panels: panels,
        activePanel: active,
        fractions: fractions,
        maximized: beside ? false : state.maximized,
      ),
    );
  }

  Future<void> activate(String tabId) {
    if (!state.tabs.any((t) => t.id == tabId)) return Future.value();
    final panels = [...state.panels];
    var index = panels.indexOf(tabId);
    if (index == -1) {
      index = state.activePanel;
      panels[index] = tabId;
    }
    return _commit(state.copyWith(panels: panels, activePanel: index));
  }

  void focusPanel(int index) {
    if (index >= 0 &&
        index < state.panels.length &&
        index != state.activePanel) {
      state = state.copyWith(activePanel: index);
      unawaited(save());
    }
  }

  Future<void> toggleMaximized() =>
      _commit(state.copyWith(maximized: !state.maximized));
  Future<void> navigate(String tabId, String location, String label) {
    if (!WorkspaceLayout.acceptsLocation(campaignId, location) ||
        !state.tabs.any((t) => t.id == tabId)) {
      return Future.value();
    }
    if (state.tabs.any(
      (t) => t.id == tabId && t.location == location && t.label == label,
    )) {
      return Future.value();
    }
    return _commit(
      state.copyWith(
        tabs: [
          for (final tab in state.tabs)
            tab.id == tabId
                ? WorkspaceTab(id: tabId, location: location, label: label)
                : tab,
        ],
      ),
    );
  }

  Future<void> close(String tabId) {
    final tabs = state.tabs.where((t) => t.id != tabId).toList();
    if (tabs.isEmpty) {
      return _commit(
        WorkspaceLayout.initial(campaignId).copyWith(
          folders: state.folders,
          filing: state.filing,
          recentKinds: state.recentKinds,
          collapsed: state.collapsed,
        ),
      );
    }
    final panels = state.panels.where((id) => id != tabId).toList();
    if (panels.isEmpty) panels.add(tabs.last.id);
    return _commit(
      state.copyWith(
        tabs: tabs,
        panels: panels,
        fractions: List.filled(panels.length, 1.0 / panels.length),
        activePanel: state.activePanel.clamp(0, panels.length - 1),
      ),
    );
  }

  void resize(int divider, double delta, double availableWidth) {
    resizePair(divider, divider + 1, delta, availableWidth, 1);
  }

  void resizePair(
    int leftIndex,
    int rightIndex,
    double delta,
    double availableWidth,
    double visibleWeight,
  ) {
    if (leftIndex < 0 ||
        rightIndex >= state.panels.length ||
        leftIndex >= rightIndex ||
        availableWidth <= 0 ||
        !availableWidth.isFinite ||
        !delta.isFinite ||
        !visibleWeight.isFinite ||
        visibleWeight <= 0) {
      return;
    }
    final fractions = [...state.fractions];
    final pair = fractions[leftIndex] + fractions[rightIndex];
    final minimum = (180 / availableWidth * visibleWeight)
        .clamp(0.05 * visibleWeight, 0.3 * visibleWeight)
        .clamp(0.0, pair / 2);
    final left = (fractions[leftIndex] + delta / availableWidth * visibleWeight)
        .clamp(minimum, pair - minimum);
    fractions[leftIndex] = left;
    fractions[rightIndex] = pair - left;
    state = state.copyWith(fractions: fractions);
  }

  Future<void> putFolder(WorkspaceFolder folder) {
    if (folder.name.trim().isEmpty || folder.name.length > 80) {
      throw ArgumentError('Invalid folder name');
    }
    final folders = [...state.folders.where((f) => f.id != folder.id), folder];
    var parent = folder.parentId;
    final seen = {folder.id};
    while (parent != null) {
      if (!seen.add(parent)) throw ArgumentError('Folder cycle');
      final matches = folders.where((f) => f.id == parent);
      if (matches.isEmpty) throw ArgumentError('Unknown parent folder');
      parent = matches.first.parentId;
    }
    return _commit(state.copyWith(folders: folders));
  }

  Future<void> deleteFolder(String id) {
    final parent = state.folders.where((f) => f.id == id).firstOrNull?.parentId;
    final folders = [
      for (final f in state.folders)
        if (f.id != id)
          WorkspaceFolder(
            id: f.id,
            name: f.name,
            parentId: f.parentId == id ? parent : f.parentId,
          ),
    ];
    final filing = {...state.filing};
    for (final entry in state.filing.entries) {
      if (entry.value == id) {
        if (parent == null) {
          filing.remove(entry.key);
        } else {
          filing[entry.key] = parent;
        }
      }
    }
    return _commit(
      state.copyWith(
        folders: folders,
        filing: filing,
        collapsed: state.collapsed.where((f) => f != id).toList(),
      ),
    );
  }

  Future<void> fileItems(Set<String> keys, String? folderId) {
    if (folderId != null && !state.folders.any((f) => f.id == folderId)) {
      throw ArgumentError('Unknown folder');
    }
    final filing = {...state.filing};
    for (final key in keys) {
      if (folderId == null) {
        filing.remove(key);
      } else {
        filing[key] = folderId;
      }
    }
    return _commit(state.copyWith(filing: filing));
  }

  Future<void> toggleFolder(String id) => _commit(
    state.copyWith(
      collapsed: state.collapsed.contains(id)
          ? state.collapsed.where((f) => f != id).toList()
          : [...state.collapsed, id],
    ),
  );
  Future<void> rememberCreation(String kind) => _commit(
    state.copyWith(
      recentKinds: [
        kind,
        ...state.recentKinds.where((value) => value != kind),
      ].take(8).toList(),
    ),
  );
}
