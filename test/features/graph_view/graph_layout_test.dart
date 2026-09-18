import 'dart:ui';

import 'package:embervault/features/graph_view/domain/graph_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('layoutForceDirected', () {
    const size = Size(1000, 1000);

    test('returns one position per node, all within bounds', () {
      final positions = layoutForceDirected(5, const [
        (0, 1),
        (1, 2),
      ], size: size);

      expect(positions, hasLength(5));
      for (final p in positions) {
        expect(p.dx, inInclusiveRange(0, size.width));
        expect(p.dy, inInclusiveRange(0, size.height));
      }
    });

    test('is deterministic for a fixed seed', () {
      final a = layoutForceDirected(
        6,
        const [(0, 1), (2, 3)],
        size: size,
        seed: 42,
      );
      final b = layoutForceDirected(
        6,
        const [(0, 1), (2, 3)],
        size: size,
        seed: 42,
      );

      expect(a, equals(b));
    });

    test(
      'connected nodes end up closer than two nodes with no edge at all',
      () {
        // A single edge pulls its two endpoints together; a third node with no
        // edges at all only ever gets pushed away by repulsion, never pulled
        // in — so it should not end up closer to node 0 than node 1 does.
        final positions = layoutForceDirected(
          3,
          const [(0, 1)],
          size: size,
          seed: 7,
        );

        final connectedDistance = (positions[0] - positions[1]).distance;
        final unconnectedDistance = (positions[0] - positions[2]).distance;

        expect(connectedDistance, lessThan(unconnectedDistance));
      },
    );

    test('handles zero and one node without throwing', () {
      expect(layoutForceDirected(0, const [], size: size), isEmpty);
      expect(layoutForceDirected(1, const [], size: size), hasLength(1));
    });
  });

  group('layoutRadial', () {
    const size = Size(1000, 1000);

    test('places the focus (index 0) at the center', () {
      final positions = layoutRadial(4, size: size);
      expect(positions[0], Offset(size.width / 2, size.height / 2));
    });

    test('places every other node at the same distance from the center', () {
      final positions = layoutRadial(5, size: size, radius: 100);
      final center = Offset(size.width / 2, size.height / 2);

      for (final p in positions.skip(1)) {
        expect((p - center).distance, closeTo(100, 0.001));
      }
    });

    test('handles zero and one node without throwing', () {
      expect(layoutRadial(0, size: size), isEmpty);
      expect(layoutRadial(1, size: size), hasLength(1));
    });
  });
}
