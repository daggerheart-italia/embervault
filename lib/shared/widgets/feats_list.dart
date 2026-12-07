import 'package:material_ui/material_ui.dart';

import '../models/feat.dart';

/// Every ability of an adversary/environment, fully expanded.
class FeatsList extends StatelessWidget {
  const FeatsList({super.key, required this.feats});

  final List<Feat> feats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final feat in feats)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feat.name, style: theme.textTheme.labelLarge),
                Text(feat.text, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}
