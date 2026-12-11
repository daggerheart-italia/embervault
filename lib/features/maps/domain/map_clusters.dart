import 'dart:ui';

/// A group of pins drawn as one marker at the group's mean position.
class PinCluster<T> {
  PinCluster(this.items, this.center);
  final List<T> items;
  final Offset center;
}

/// Greedy grid clustering in screen space: pins whose screen positions fall in
/// the same [cell]-sized square are merged. O(n) per call, so it is cheap to
/// redo on every zoom change.
List<PinCluster<T>> clusterPins<T>(
  List<T> pins,
  Offset Function(T) screenPosition,
  double cell,
) {
  final cells = <(int, int), List<T>>{};
  for (final p in pins) {
    final o = screenPosition(p);
    (cells[((o.dx / cell).floor(), (o.dy / cell).floor())] ??= []).add(p);
  }
  return [
    for (final items in cells.values)
      PinCluster(
        items,
        items.map(screenPosition).reduce((a, b) => a + b) /
            items.length.toDouble(),
      ),
  ];
}
