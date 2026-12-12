import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../data/db/database_provider.dart';

/// Fear values over time for a campaign, oldest first, capped to the most
/// recent [fearSparklineLimit] changes.
const fearSparklineLimit = 40;

final fearSeriesProvider = StreamProvider.autoDispose.family<List<int>, String>(
  (ref, campaignId) {
    final db = ref.watch(appDatabaseProvider);
    final query = db.select(db.fearHistory)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(fearSparklineLimit);
    return query.watch().map(
      (rows) => [for (final r in rows.reversed) r.newValue],
    );
  },
);

/// A tiny line chart of the campaign's Fear. Empty (zero size) until there are
/// at least two points, so a fresh campaign shows nothing.
class FearSparkline extends ConsumerWidget {
  const FearSparkline({super.key, required this.campaignId, this.height = 36});
  final String campaignId;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(fearSeriesProvider(campaignId)).value ?? const [];
    if (series.length < 2) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    return Semantics(
      label: 'Fear: ${series.last}',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: SparklinePainter(series, palette.fear)),
      ),
    );
  }
}

class SparklinePainter extends CustomPainter {
  SparklinePainter(this.values, this.color);
  final List<int> values;
  final Color color;

  /// Points in canvas coordinates; exposed for tests.
  List<Offset> points(Size size) {
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final span = (max - min) == 0 ? 1 : (max - min);
    const pad = 3.0;
    return [
      for (var i = 0; i < values.length; i++)
        Offset(
          pad + (size.width - 2 * pad) * i / (values.length - 1),
          size.height -
              pad -
              (size.height - 2 * pad) * (values[i] - min) / span,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final pts = points(size);
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(pts.last, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SparklinePainter old) =>
      old.color != color || old.values != values;
}
