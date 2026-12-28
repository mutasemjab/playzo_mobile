import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:playzo/app.dart';
import 'package:playzo/core/environment.dart';
import 'package:playzo/features/settings/settings_cubit.dart';
import 'package:playzo/ui/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';

void main() {
  Future<SettingsCubit> start(
    WidgetTester tester,
    Size size, {
    TestCatalog? catalog,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsCubit(prefs);
    addTearDown(settings.close);
    final arena = TestArena();
    when(() => arena.competitions(1))
        .thenAnswer((_) async => const Batch([], false));
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(
            value: Environment(
              Uri.parse('https://app.example.org/api/v1'),
              local: false,
            ),
          ),
          RepositoryProvider<Accounts>.value(value: TestAccounts()),
          RepositoryProvider<Catalog>.value(value: catalog ?? TestCatalog()),
          RepositoryProvider<Arena>.value(value: arena),
        ],
        child: BlocProvider.value(value: settings, child: const PlayzoApp()),
      ),
    );
    await tick(tester);
    return settings;
  }

  testWidgets(
    'RTL swipe advances the game, profile preferences persist in English and light mode',
    (tester) async {
      final settings = await start(tester, const Size(390, 844));
      expect(find.text('Orbit 1'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('Orbit 1'))),
        TextDirection.rtl,
      );
      await tester.drag(find.byType(PageView), const Offset(0, -520));
      await tick(tester);
      expect(find.text('Orbit 2'), findsOneWidget);
      await tester.tap(find.text('حسابي'));
      await tick(tester);
      await tester.tap(find.text('English'));
      await tick(tester);
      expect(
        Directionality.of(tester.element(find.text('Profile').first)),
        TextDirection.ltr,
      );
      await tester.tap(find.byType(SwitchListTile));
      await tick(tester);
      final restored = SettingsCubit(await SharedPreferences.getInstance());
      expect(restored.state, (arabic: false, dark: false));
      expect(settings.state, restored.state);
      expect(
        Theme.of(tester.element(find.text('Profile').first)).brightness,
        Brightness.light,
      );
      await restored.close();
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(1240, 790),
  ]) {
    testWidgets('feed, search and profile fit $size', (tester) async {
      final settings = await start(tester, size);
      expect(find.text('العب الآن'), findsOneWidget);
      await tester.tap(find.text('استكشف').first);
      await tick(tester);
      await tester.tap(find.text('حسابي').last);
      await tick(tester);
      await settings.language(false);
      await tick(tester);
      await tester.tap(find.text('Play').last);
      await tick(tester);
      expect(find.text('Play now'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('offline launch has an actionable retry', (tester) async {
    final catalog = TestCatalog()
      ..response = (n) async {
        if (n == 1) throw Problem.offline;
        return Batch([game(1)], false);
      };
    await start(tester, const Size(390, 844), catalog: catalog);
    expect(find.text('Orbit 1'), findsNothing);
    final button = find.textContaining('المحاولة');
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tick(tester);
    expect(find.text('Orbit 1'), findsOneWidget);
  });
}

Future<void> tick(WidgetTester tester) async {
  // Animated stars keep scheduling frames. Advance a bounded number of frames.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
