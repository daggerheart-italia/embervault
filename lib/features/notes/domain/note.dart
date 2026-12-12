import 'package:flutter/foundation.dart';

@immutable
class Note {
  const Note({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.contentMarkdown,
    required this.isPinned,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
    this.parentId,
    this.deletedAt,
    this.gmOnly = false,
  });

  final String id;
  final String campaignId;
  final String title;
  final String contentMarkdown;
  final bool isPinned;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The page this note is nested under, or null for a top-level note.
  final String? parentId;

  /// Set while the note is in the trash.
  final DateTime? deletedAt;

  /// Never published in Markdown/HTML exports (ADR-016).
  final bool gmOnly;
}

/// The subpage tree of [notes] as (note, depth) in display order: roots first
/// in the given order, each followed by its descendants. Notes whose parent is
/// missing from [notes] (e.g. filtered out by a search) are shown as roots.
List<(Note, int)> flattenNoteTree(List<Note> notes) {
  final ids = {for (final n in notes) n.id};
  final children = <String?, List<Note>>{};
  for (final n in notes) {
    final key = n.parentId != null && ids.contains(n.parentId)
        ? n.parentId
        : null;
    (children[key] ??= []).add(n);
  }
  final out = <(Note, int)>[];
  void walk(String? parent, int depth, Set<String> seen) {
    for (final n in children[parent] ?? const <Note>[]) {
      if (!seen.add(n.id)) continue; // a corrupt cycle must not loop forever
      out.add((n, depth));
      walk(n.id, depth + 1, seen);
    }
  }

  walk(null, 0, {});
  return out;
}

/// The chain of ancestors of [note] from the top-level page down to its parent.
List<Note> noteAncestors(Note note, List<Note> notes) {
  final byId = {for (final n in notes) n.id: n};
  final chain = <Note>[];
  final seen = {note.id};
  var parent = note.parentId == null ? null : byId[note.parentId];
  while (parent != null && seen.add(parent.id)) {
    chain.insert(0, parent);
    parent = parent.parentId == null ? null : byId[parent.parentId];
  }
  return chain;
}
