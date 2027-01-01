import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:playzo/app.dart';
import 'package:playzo/core/environment.dart';
import 'package:playzo/domain/peer_link.dart';
import 'package:playzo/features/settings/settings_cubit.dart';
import 'package:playzo/ui/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fixtures.dart';

void main() {
  late FakeWeb web;
  setUp(() => WebViewPlatform.instance = web = FakeWeb());

  Future<SettingsCubit> start(
    WidgetTester tester,
    Size size, {
    TestCatalog? catalog,
    TestArena? arena,
    Player? account,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    // Saved by the version that only had Arabic and English.
    SharedPreferences.setMockInitialValues({'ar': true});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsCubit(prefs);
    addTearDown(settings.close);
    arena ??= TestArena();
    when(
      () => arena!.competitions(1),
    ).thenAnswer((_) async => const Batch([], false));
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(
            value: Environment(
              Uri.parse('https://app.example.org/api/v1'),
              local: false,
            ),
          ),
          RepositoryProvider<Accounts>.value(value: TestAccounts(account)),
          RepositoryProvider<Catalog>.value(value: catalog ?? TestCatalog()),
          RepositoryProvider<Arena>.value(value: arena),
          RepositoryProvider<Live>.value(value: TestLive()),
          RepositoryProvider<LinkFactory>.value(value: (_) => TestLink()),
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
      // Turning back before letting go stays on the same game.
      final finger = await tester.startGesture(const Offset(195, 500));
      await finger.moveBy(const Offset(0, -60));
      await finger.moveBy(const Offset(0, -150));
      await finger.moveBy(const Offset(0, 40));
      await finger.up();
      await tick(tester);
      expect(find.text('Orbit 1'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(0, -150));
      await tick(tester);
      expect(find.text('Orbit 2'), findsOneWidget);
      await tester.tap(find.text('حسابي'));
      await tick(tester);
      await tester.tap(find.text('العربية'));
      await tick(tester);
      await tester.tap(find.text('English'));
      await tick(tester);
      expect(
        Directionality.of(tester.element(find.text('Profile').first)),
        TextDirection.ltr,
      );
      await tester.ensureVisible(find.byType(SwitchListTile));
      await tick(tester);
      await tester.tap(find.byType(SwitchListTile));
      await tick(tester);
      final restored = SettingsCubit(await SharedPreferences.getInstance());
      expect(restored.state, (lang: 'en', dark: false, live: true));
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
      expect(find.text('Orbit 1'), findsWidgets);
      await tester.tap(find.text('استكشف').first);
      await tick(tester);
      await tester.tap(find.text('حسابي').last);
      await tick(tester);
      await settings.language('de');
      await tick(tester);
      await tester.tap(find.text('Spielen').last);
      await tick(tester);
      expect(find.text('Orbit 1'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a single search result continues with the main feed', (
    tester,
  ) async {
    final catalog = TestCatalog();
    catalog.response = (_) async => Batch([
      if (catalog.queries.last.search != null)
        game(9)
      else ...[
        game(1),
        game(2),
      ],
    ], false);
    await start(tester, const Size(390, 844), catalog: catalog);
    await tester.tap(find.text('استكشف').first);
    await tick(tester);
    await tester.enterText(find.byType(TextField), 'nine');
    await tick(tester);
    await tester.tap(find.text('Orbit 9'));
    await tick(tester);
    await tester.drag(find.byType(PageView).last, const Offset(0, -520));
    await tick(tester);
    expect(find.text('Orbit 1'), findsOneWidget);
  });

  testWidgets('games start by themselves, one at a time, with like and save', (
    tester,
  ) async {
    final catalog = TestCatalog(), arena = TestArena();
    for (final id in [1, 2]) {
      when(() => arena.start(id)).thenAnswer((_) async => Round(id: 'r$id'));
      when(
        () => arena.finish('r$id'),
      ).thenAnswer((_) async => const Result(score: 0));
      when(
        () => arena.pulse('r$id', leave: true),
      ).thenAnswer((_) async => null);
    }
    when(() => catalog.save(1, liked: true)).thenAnswer((_) async {});
    when(() => catalog.save(1, favorite: true)).thenThrow(Problem.server);
    await start(
      tester,
      const Size(390, 844),
      catalog: catalog,
      arena: arena,
      account: player,
    );
    expect(web.rounds, hasLength(1));
    expect(web.rounds.single, contains('"id":"r1"'));

    // Marking the game keeps the same round running.
    await tester.tap(find.byTooltip('أعجبني').first);
    await tick(tester);
    expect(find.byTooltip('إلغاء الإعجاب'), findsOneWidget);
    await tester.tap(find.byTooltip('أضف للمفضلة').first);
    await tick(tester);
    expect(find.byTooltip('احذف من المفضلة'), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tick(tester); // The error message leaves the bar.
    }
    await tester.tap(find.byTooltip('خيارات').first);
    await tick(tester);
    expect(find.text('إعادة الجولة'), findsOneWidget);
    await tester.tapAt(const Offset(190, 90));
    await tick(tester);
    expect(find.text('إعادة الجولة'), findsNothing);
    expect(web.rounds, hasLength(1));

    await tester.drag(find.byType(PageView), const Offset(0, -520));
    await tick(tester);
    expect(web.rounds, hasLength(2));
    expect(web.rounds.last, contains('"id":"r2"'));

    // Another tab stops the round.
    await tester.tap(find.text('حسابي'));
    await tick(tester);
    verify(() => arena.pulse('r2', leave: true)).called(1);
    expect(tester.takeException(), isNull);
  });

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
