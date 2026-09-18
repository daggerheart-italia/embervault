import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/features/entity_links/domain/entity_link.dart';
import 'package:embervault/features/graph_view/domain/graph_data.dart';
import 'package:flutter_test/flutter_test.dart';

EntityLink _link(String sourceId, String targetType, String targetId) =>
    EntityLink(
      id: 'link-$sourceId-$targetId',
      campaignId: 'c1',
      sourceType: EntityTypes.note,
      sourceId: sourceId,
      targetType: targetType,
      targetId: targetId,
    );

void main() {
  group('buildGraphData (global)', () {
    test('collects every distinct entity that appears in a link', () {
      final graph = buildGraphData([
        _link('note-a', EntityTypes.note, 'note-b'),
        _link('note-a', EntityTypes.character, 'char-1'),
      ]);

      expect(graph.nodes, hasLength(3));
      expect(
        graph.nodes,
        containsAll([
          const EntityRef(EntityTypes.note, 'note-a'),
          const EntityRef(EntityTypes.note, 'note-b'),
          const EntityRef(EntityTypes.character, 'char-1'),
        ]),
      );
      expect(graph.edges, hasLength(2));
    });

    test('an entity with no links simply does not appear', () {
      final graph = buildGraphData([
        _link('note-a', EntityTypes.note, 'note-b'),
      ]);

      expect(
        graph.nodes.contains(const EntityRef(EntityTypes.note, 'orphan')),
        isFalse,
      );
    });

    test('de-duplicates a node referenced by multiple links', () {
      final graph = buildGraphData([
        _link('note-a', EntityTypes.note, 'note-b'),
        _link('note-c', EntityTypes.note, 'note-b'),
      ]);

      expect(graph.nodes.where((r) => r.id == 'note-b'), hasLength(1));
    });

    test('empty input produces an empty graph', () {
      final graph = buildGraphData(const []);
      expect(graph.nodes, isEmpty);
      expect(graph.edges, isEmpty);
    });
  });

  group('buildGraphData (local, focused)', () {
    const focus = EntityRef(EntityTypes.note, 'note-a');

    test('includes the focus plus its direct neighbors only', () {
      final graph = buildGraphData([
        _link('note-a', EntityTypes.note, 'note-b'),
        _link('note-c', EntityTypes.note, 'note-d'), // unrelated to the focus
      ], focus: focus);

      expect(graph.nodes, hasLength(2));
      expect(graph.nodes.first, focus, reason: 'focus is always node 0');
      expect(
        graph.nodes.contains(const EntityRef(EntityTypes.note, 'note-d')),
        isFalse,
      );
    });

    test('a neighbor reached via an incoming link is still included', () {
      final graph = buildGraphData([
        _link('note-b', EntityTypes.note, 'note-a'),
      ], focus: focus);

      expect(
        graph.nodes,
        contains(const EntityRef(EntityTypes.note, 'note-b')),
      );
    });

    test(
      'includes an edge between two neighbors of the focus, if one exists',
      () {
        final graph = buildGraphData([
          _link('note-a', EntityTypes.note, 'note-b'),
          _link('note-a', EntityTypes.note, 'note-c'),
          _link('note-b', EntityTypes.note, 'note-c'),
        ], focus: focus);

        expect(graph.nodes, hasLength(3));
        expect(graph.edges, hasLength(3));
      },
    );
  });
}
