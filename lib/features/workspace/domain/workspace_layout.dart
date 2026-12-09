import 'dart:collection';

/// Device-local workspace preferences, partitioned by campaign. Entity data
/// remains in the existing repositories; tabs store routes, never copies.
class WorkspaceTab {
  const WorkspaceTab({
    required this.id,
    required this.location,
    required this.label,
  });
  final String id, location, label;
  Map<String, Object> toJson() => {
    'id': id,
    'location': location,
    'label': label,
  };
}

class WorkspaceFolder {
  const WorkspaceFolder({required this.id, required this.name, this.parentId});
  final String id, name;
  final String? parentId;
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'parentId': parentId,
  };
}

class WorkspaceItem {
  const WorkspaceItem({
    required this.id,
    required this.type,
    required this.title,
    required this.location,
    this.description = '',
    this.updatedAt = 0,
  });
  final String id, type, title, location, description;
  final int updatedAt;
  String get key => '$type:$id';
}

class WorkspaceLayout {
  WorkspaceLayout({
    required List<WorkspaceTab> tabs,
    required List<String> panels,
    required List<double> fractions,
    this.activePanel = 0,
    this.maximized = false,
    List<WorkspaceFolder> folders = const [],
    Map<String, String> filing = const {},
    List<String> recentKinds = const [],
    List<String> collapsed = const [],
  }) : tabs = _list(tabs),
       panels = _list(panels),
       fractions = _list(fractions),
       folders = _list(folders),
       filing = filing is UnmodifiableMapView<String, String>
           ? filing
           : UnmodifiableMapView(Map.of(filing)),
       recentKinds = _list(recentKinds),
       collapsed = _list(collapsed);
  static List<T> _list<T>(List<T> value) => value is UnmodifiableListView<T>
      ? value
      : UnmodifiableListView(List.of(value));
  final List<WorkspaceTab> tabs;
  final List<String> panels;
  final List<double> fractions;
  final int activePanel;
  final bool maximized;
  final List<WorkspaceFolder> folders;
  final Map<String, String> filing;
  final List<String> recentKinds, collapsed;
  String get activeTabId => panels[activePanel];

  static WorkspaceLayout initial(String campaignId) => WorkspaceLayout(
    tabs: [
      WorkspaceTab(
        id: 'overview',
        location: '/campaigns/${Uri.encodeComponent(campaignId)}',
        label: '',
      ),
    ],
    panels: ['overview'],
    fractions: [1],
  );

  static bool acceptsLocation(String campaignId, String location) {
    final uri = Uri.tryParse(location);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.pathSegments.contains('..')) {
      return false;
    }
    final prefix = '/campaigns/${Uri.encodeComponent(campaignId)}';
    return (uri.path == prefix || uri.path.startsWith('$prefix/')) &&
            !uri.path.startsWith('$prefix/workspace') ||
        (!uri.hasScheme &&
            !uri.hasAuthority &&
            [
              '/library/reference/',
              '/library/adversaries/',
              '/library/environments/',
            ].any(uri.path.startsWith));
  }

  static WorkspaceLayout restore(String campaignId, Object? raw) {
    if (raw is! Map) return initial(campaignId);
    try {
      final tabs = <WorkspaceTab>[];
      for (final entry in (raw['tabs'] as List? ?? const []).take(32)) {
        if (entry is! Map ||
            entry['id'] is! String ||
            entry['location'] is! String) {
          continue;
        }
        final id = entry['id'] as String;
        final location = entry['location'] as String;
        if (id.isEmpty ||
            tabs.any((tab) => tab.id == id) ||
            !acceptsLocation(campaignId, location)) {
          continue;
        }
        tabs.add(
          WorkspaceTab(
            id: id,
            location: location,
            label: entry['label'] as String? ?? '',
          ),
        );
      }
      if (tabs.isEmpty) return initial(campaignId);
      final panels = (raw['panels'] as List? ?? const [])
          .whereType<String>()
          .where((id) => tabs.any((tab) => tab.id == id))
          .toSet()
          .take(3)
          .toList();
      if (panels.isEmpty) panels.add(tabs.first.id);
      final values = (raw['fractions'] as List? ?? const [])
          .whereType<num>()
          .map((n) => n.toDouble())
          .toList();
      final valid =
          values.length == panels.length &&
          values.every((n) => n.isFinite && n > 0);
      final total = valid ? values.fold<double>(0, (a, b) => a + b) : 1.0;
      final fractions = valid
          ? values.map((n) => n / total).toList()
          : List.filled(panels.length, 1.0 / panels.length);
      final folders = <WorkspaceFolder>[];
      for (final f in (raw['folders'] as List? ?? const [])) {
        if (f is Map &&
            f['id'] is String &&
            f['name'] is String &&
            (f['name'] as String).trim().isNotEmpty &&
            !folders.any((other) => other.id == f['id'])) {
          folders.add(
            WorkspaceFolder(
              id: f['id'] as String,
              name: f['name'] as String,
              parentId: f['parentId'] as String?,
            ),
          );
        }
      }
      final sanitized = [
        for (final folder in folders)
          WorkspaceFolder(
            id: folder.id,
            name: folder.name,
            parentId: _safeParent(folder, folders),
          ),
      ];
      final filing = <String, String>{};
      final sourceFiling = raw['filing'];
      if (sourceFiling is Map) {
        for (final entry in sourceFiling.entries) {
          if (entry.key is String &&
              entry.value is String &&
              sanitized.any((f) => f.id == entry.value)) {
            filing[entry.key as String] = entry.value as String;
          }
        }
      }
      return WorkspaceLayout(
        tabs: tabs,
        panels: panels,
        fractions: fractions,
        activePanel: ((raw['activePanel'] as num?)?.toInt() ?? 0).clamp(
          0,
          panels.length - 1,
        ),
        maximized: raw['maximized'] == true,
        folders: sanitized,
        filing: filing,
        recentKinds: (raw['recentKinds'] as List? ?? const [])
            .whereType<String>()
            .take(8)
            .toList(),
        collapsed: (raw['collapsed'] as List? ?? const [])
            .whereType<String>()
            .where((id) => sanitized.any((f) => f.id == id))
            .toList(),
      );
    } catch (_) {
      return initial(campaignId);
    }
  }

  static String? _safeParent(
    WorkspaceFolder folder,
    List<WorkspaceFolder> folders,
  ) {
    var parent = folder.parentId;
    final seen = {folder.id};
    while (parent != null) {
      if (!seen.add(parent)) return null;
      final matches = folders.where((f) => f.id == parent);
      if (matches.isEmpty) return null;
      parent = matches.first.parentId;
    }
    return folder.parentId;
  }

  WorkspaceLayout copyWith({
    List<WorkspaceTab>? tabs,
    List<String>? panels,
    List<double>? fractions,
    int? activePanel,
    bool? maximized,
    List<WorkspaceFolder>? folders,
    Map<String, String>? filing,
    List<String>? recentKinds,
    List<String>? collapsed,
  }) => WorkspaceLayout(
    tabs: tabs ?? this.tabs,
    panels: panels ?? this.panels,
    fractions: fractions ?? this.fractions,
    activePanel: activePanel ?? this.activePanel,
    maximized: maximized ?? this.maximized,
    folders: folders ?? this.folders,
    filing: filing ?? this.filing,
    recentKinds: recentKinds ?? this.recentKinds,
    collapsed: collapsed ?? this.collapsed,
  );
  Map<String, Object> toJson() => {
    'version': 1,
    'tabs': tabs.map((t) => t.toJson()).toList(),
    'panels': panels,
    'fractions': fractions,
    'activePanel': activePanel,
    'maximized': maximized,
    'folders': folders.map((f) => f.toJson()).toList(),
    'filing': filing,
    'recentKinds': recentKinds,
    'collapsed': collapsed,
  };
}
