import 'package:material_ui/material_ui.dart';
import '../../l10n/generated/app_localizations.dart';

/// Compact "label  [-]  current/max  [+]" row used everywhere a GM needs to
/// adjust a live number with one tap: Fear, HP/Stress/Armor/Hope, countdowns.
/// Deliberately not a dot-meter — a single tap per +/-1 is faster and
/// unambiguous than tapping a specific dot in a row.
class NumericStepper extends StatelessWidget {
  const NumericStepper({
    super.key,
    required this.label,
    required this.value,
    this.max,
    required this.onDecrement,
    required this.onIncrement,
    this.color,
  });

  final String label;
  final int value;
  final int? max;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          tooltip: label.isEmpty
              ? l10n.decreaseValue
              : '${l10n.decreaseValue}: $label',
          onPressed: onDecrement,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48),
          child: Text(
            max == null ? '$value' : '$value/$max',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          tooltip: label.isEmpty
              ? l10n.increaseValue
              : '${l10n.increaseValue}: $label',
          onPressed: onIncrement,
        ),
      ],
    );
  }
}
