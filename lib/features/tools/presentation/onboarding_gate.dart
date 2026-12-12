import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/tool_modules.dart';

/// Shows the first-run tour once (flag in the local settings store), over
/// [child]. Dismissing it by any route counts as seen.
class OnboardingGate extends ConsumerStatefulWidget {
  const OnboardingGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<OnboardingGate> {
  @override
  void initState() {
    super.initState();
    final store = ref.read(localSettingsStoreProvider);
    if (store.get<bool>(onboardingSeenKey) == true) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => const OnboardingTour(),
      );
      await store.set(onboardingSeenKey, true);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class OnboardingTour extends StatefulWidget {
  const OnboardingTour({super.key});

  @override
  State<OnboardingTour> createState() => _OnboardingTourState();
}

class _OnboardingTourState extends State<OnboardingTour> {
  var _step = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      (l10n.tourCampaignsTitle, l10n.tourCampaignsBody),
      (l10n.tourKnowledgeTitle, l10n.tourKnowledgeBody),
      (l10n.tourSpaceTitle, l10n.tourSpaceBody),
      (l10n.tourSafetyTitle, l10n.tourSafetyBody),
    ];
    final last = _step == steps.length - 1;
    return AlertDialog(
      title: Text(steps[_step].$1),
      content: Text(steps[_step].$2),
      actions: [
        if (!last)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.tourSkip),
          ),
        if (_step > 0)
          TextButton(
            onPressed: () => setState(() => _step--),
            child: Text(l10n.tourBack),
          ),
        FilledButton(
          onPressed: last
              ? () => Navigator.pop(context)
              : () => setState(() => _step++),
          child: Text(last ? l10n.tourDone : l10n.tourNext),
        ),
      ],
    );
  }
}
