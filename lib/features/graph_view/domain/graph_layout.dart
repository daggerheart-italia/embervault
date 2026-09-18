import 'dart:math';
import 'dart:ui';

/// Fruchterman-Reingold-style force-directed layout: every pair of nodes
/// repels, every edge attracts, and a linearly-cooling "temperature" caps
/// how far a node can move per iteration so the simulation converges
/// instead of oscillating. Used for Graph View's global mode, where there's
/// no natural center to layout around.
///
/// Deterministic for a given [seed] (starting positions are the only
/// randomness) — same graph in, same layout out, which keeps tests and the
/// UI predictable across rebuilds.
List<Offset> layoutForceDirected(
  int nodeCount,
  List<(int, int)> edges, {
  required Size size,
  int iterations = 300,
  int seed = 1,
}) {
  if (nodeCount == 0) return const [];
  final random = Random(seed);
  final area = size.width * size.height;
  final k = sqrt(area / nodeCount);

  final positions = [
    for (var i = 0; i < nodeCount; i++)
      Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      ),
  ];
  if (nodeCount == 1) return positions;

  var temperature = size.width / 10;
  final cooling = temperature / iterations;

  for (var iter = 0; iter < iterations; iter++) {
    final displacement = List.filled(nodeCount, Offset.zero);

    for (var i = 0; i < nodeCount; i++) {
      for (var j = i + 1; j < nodeCount; j++) {
        var delta = positions[i] - positions[j];
        var distance = delta.distance;
        if (distance < 0.01) {
          delta = Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5);
          distance = max(delta.distance, 0.01);
        }
        final force = (k * k) / distance;
        final unit = delta / distance;
        displacement[i] += unit * force;
        displacement[j] -= unit * force;
      }
    }

    for (final (a, b) in edges) {
      if (a == b) continue;
      final delta = positions[a] - positions[b];
      final distance = max(delta.distance, 0.01);
      final force = (distance * distance) / k;
      final unit = delta / distance;
      displacement[a] -= unit * force;
      displacement[b] += unit * force;
    }

    for (var i = 0; i < nodeCount; i++) {
      final disp = displacement[i];
      final dist = max(disp.distance, 0.01);
      final capped = disp / dist * min(dist, temperature);
      final next = positions[i] + capped;
      positions[i] = Offset(
        next.dx.clamp(0, size.width),
        next.dy.clamp(0, size.height),
      );
    }

    temperature -= cooling;
  }

  return positions;
}

/// Local Graph View's layout: node 0 (the focused entity) fixed at the
/// center, every other node placed evenly around it on a circle. No
/// simulation needed — deterministic, jitter-free, and visually makes the
/// "this is the entity you're centered on" relationship obvious in a way a
/// force layout (which has no inherent center) wouldn't.
List<Offset> layoutRadial(
  int nodeCount, {
  required Size size,
  double radius = 160,
}) {
  if (nodeCount == 0) return const [];
  final center = Offset(size.width / 2, size.height / 2);
  if (nodeCount == 1) return [center];

  final positions = List.filled(nodeCount, center);
  final ringCount = nodeCount - 1;
  final angleStep = 2 * pi / ringCount;
  for (var i = 0; i < ringCount; i++) {
    final angle = i * angleStep;
    positions[i + 1] =
        center + Offset(radius * cos(angle), radius * sin(angle));
  }
  return positions;
}
