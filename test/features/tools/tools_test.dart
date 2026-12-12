import 'package:embervault/core/core_providers.dart';
import 'package:embervault/features/tools/data/tool_modules.dart';
import 'package:embervault/features/tools/presentation/fear_sparkline.dart';
import 'package:embervault/features/tools/presentation/onboarding_gate.dart';
import 'package:embervault/features/tools/presentation/tools_settings_card.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils/fake_local_settings_store.dart';

Widget _app(FakeLocalSettingsStore store, Widget home) => ProviderScope(
  overrides: [localSettingsStoreProvider.overrideWithValue(store)],
  child: MaterialApp(
    localizationsDelegates: appLocalizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: home)),
  ),
);

void main() {
  test(
    'every module is on by default and a switch survives a restart',
    () async {
      final store = FakeLocalSettingsStore();
      final first = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(first.dispose);
      expect(first.read(disabledToolsProvider), isEmpty);
      await first
          .read(disabledToolsProvider.notifier)
          .setEnabled(ToolModule.maps, false);

      final second = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(second.dispose);
      expect(second.read(disabledToolsProvider), {ToolModule.maps});
      await second
          .read(disabledToolsProvider.notifier)
          .setEnabled(ToolModule.maps, true);
      expect(second.read(disabledToolsProvider), isEmpty);
    },
  );

  test('unknown stored module names are ignored', () {
    final store = FakeLocalSettingsStore();
    store.set(DisabledTools.key, ['maps', 'removed-in-a-future-version', 3]);
    final c = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    expect(c.read(disabledToolsProvider), {ToolModule.maps});
  });

  testWidgets('the settings card toggles a module', (tester) async {
    final store = FakeLocalSettingsStore();
    await tester.pumpWidget(_app(store, const ToolsSettingsCard()));
    await tester.tap(find.byKey(const ValueKey('tool-timeline')));
    await tester.pump();
    expect(store.get<List<dynamic>>(DisabledTools.key), ['timeline']);
  });

  group('sparkline', () {
    test('maps the lowest value to the bottom and the highest to the top', () {
      final p = SparklinePainter(const [2, 8, 5], const Color(0xFF000000));
      final pts = p.points(const Size(100, 40));
      expect(pts.first.dx, lessThan(pts.last.dx));
      expect(pts[1].dy, lessThan(pts[0].dy)); // 8 is drawn above 2
      expect(pts[0].dy, closeTo(37, .001)); // bottom padding
      expect(pts[1].dy, closeTo(3, .001)); // top padding
    });

    test('a flat series does not divide by zero', () {
      final p = SparklinePainter(const [4, 4, 4], const Color(0xFF000000));
      expect(p.points(const Size(60, 30)).every((o) => o.dy.isFinite), isTrue);
    });
  });

  testWidgets('the tour shows once, then never again', (tester) async {
    final store = FakeLocalSettingsStore(initialValues: {});
    await tester.pumpWidget(
      _app(store, const OnboardingGate(child: Text('home'))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.byType(FilledButton)); // next
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).first); // skip
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(store.get<bool>(onboardingSeenKey), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      _app(store, const OnboardingGate(child: Text('home'))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
