import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzo/core/environment.dart';
import 'package:playzo/data/catalog_api.dart';
import 'package:playzo/data/client.dart';
import 'package:playzo/data/packaged_catalog.dart';
import 'package:playzo/domain/game_names.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/features/settings/settings_cubit.dart';
import 'package:playzo/l10n/strings.dart';
import 'package:playzo/ui/art.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoVault implements TokenVault {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String? token) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = PackagedCatalog(
    Uri.parse('https://playzo.mutasemjaber.online/api/v1'),
  );

  test(
    'Preview pagination contains 77 distinct cards with bundled artwork',
    () async {
      final seen = <int>[];
      final external = <Uri>{};
      while (true) {
        final batch = await catalog.list(originalsOnly: false, exclude: seen);
        for (final game in batch.items) {
          expect(game.localPreview, isTrue);
          expect(seen, isNot(contains(game.id)));
          seen.add(game.id);
          if (game.external) external.add(game.url);
          expect(
            await rootBundle.loadString(game.localCover!),
            contains('<svg'),
          );
        }
        if (!batch.more) break;
      }
      expect(seen, hasLength(77));
      expect(external, hasLength(50));
      expect((await catalog.details(-1)).game.original, 'quiz');
    },
  );

  test('the reel repeats nothing until every game was seen', () async {
    SharedPreferences.setMockInitialValues({'seen_games': '9,1'});
    final prefs = await SharedPreferences.getInstance();
    final sent = <Map<String, dynamic>>[];
    final http = Dio(BaseOptions(baseUrl: 'https://app.example.org/api/v1/'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            sent.add(request.data as Map<String, dynamic>);
            handler.reject(
              DioException.connectionError(
                requestOptions: request,
                reason: 'offline',
              ),
            );
          },
        ),
      );
    final env = Environment(
      Uri.parse('https://app.example.org/api/v1'),
      local: false,
    );
    // Every round is a new start of the app. The player sees five games.
    final shown = <int>[];
    for (var visit = 0; visit < 20; visit++) {
      final api = CatalogApi(
        Client(env, _NoVault(), () => 'en', http: http),
        prefs,
      );
      final batch = await api.list(Shelf.feed, reel: true);
      for (final game in batch.items.take(5)) {
        api.seen(game.id);
        shown.add(game.id);
      }
    }
    expect(base64Decode(sent.first['seen'] as String), [2, 2]);
    expect(shown.take(25).toSet(), hasLength(25));
    expect(shown.toSet(), hasLength(27));
    for (var i = 10; i < shown.length; i++) {
      expect(shown.sublist(i - 10, i), isNot(contains(shown[i])));
    }
  });

  test('every language names every game, category and string', () async {
    final catalogNames = (await catalog.list(
      originalsOnly: false,
    )).items.map((game) => game.category.name).toSet();
    expect(
      Strings.supportedLocales.map((l) => l.languageCode).toSet(),
      SettingsCubit.languages.keys.toSet(),
    );
    String keys(String source) =>
        (RegExp(
                r'^ "((?:[^"\\]|\\.)*)": "(.*)"',
                multiLine: true,
              ).allMatches(source).map((m) {
                // Labels followed by a number end with a space in every language.
                expect(m[1]!.endsWith(' '), m[2]!.endsWith(' '), reason: m[0]);
                return m[1]!;
              }).toList()
              ..sort())
            .join('\n');
    final english = keys(
      await rootBundle.loadString('assets/originals/words/es.js'),
    );
    for (final lang in SettingsCubit.languages.keys) {
      if (lang == 'ar' || lang == 'en') continue;
      expect(
        GameNames.games[lang]!.keys.toSet(),
        Originals.labels.keys.toSet(),
      );
      expect(GameNames.categories[lang]!.keys, containsAll(catalogNames));
      final words = keys(
        await rootBundle.loadString('assets/originals/words/$lang.js'),
      );
      // Letter puzzles without a Chinese answer stay in English.
      if (lang != 'zh') expect(words, english, reason: lang);
    }
  });

  test('Originals are self-contained in every language', () async {
    final batch = await catalog.list(originalsOnly: true);
    final second = await catalog.list(originalsOnly: true, page: 2);
    final items = [...batch.items, ...second.items];
    expect(items, hasLength(27));
    for (final game in items) {
      for (final lang in SettingsCubit.languages.keys) {
        final doc = await Originals.document(game.original!, lang);
        expect(doc, contains('lang="$lang"'));
        expect(
          doc.contains('window.playzoWords='),
          !const ['ar', 'en'].contains(lang),
        );
        expect(doc, contains('data-game="${game.original}"'));
        expect(doc, isNot(contains('__ASSETS__')));
        expect(doc, isNot(contains('<script src=')));
        expect(doc, contains('playzo:init'));
      }
    }
    await expectLater(
      Originals.document('invalid', 'ar'),
      throwsA(Problem.unsupported),
    );
  });
}
