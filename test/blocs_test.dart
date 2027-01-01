import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:playzo/core/async_state.dart';
import 'package:playzo/core/environment.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/features/account/account_bloc.dart';
import 'package:playzo/features/catalog/catalog_bloc.dart';
import 'package:playzo/features/play/play_bloc.dart';

import 'fixtures.dart';

void main() {
  late TestCatalog catalog;
  late TestArena arena;
  setUp(() {
    catalog = TestCatalog();
    arena = TestArena();
  });

  test(
    'only same-origin share URLs with the expected mount and code launch',
    () {
      final config = Environment(
        Uri.parse('https://playzo.test/v2/api/v1'),
        local: false,
      );
      final code = 'aB01' * 8;
      String? parse(String url) => config.inviteCode(Uri.parse(url));
      expect(parse('https://playzo.test/v2/s/$code'), code);
      for (final url in [
        'https://other.test/v2/s/$code',
        'https://playzo.test:8443/v2/s/$code',
        'https://playzo.test/s/$code',
        'https://playzo.test/v2/s/${code}x',
        'http://playzo.test/v2/s/$code',
        'javascript:noop()',
      ]) {
        expect(parse(url), isNull);
      }
      expect(
        config.permits(Uri.parse('https://name:pass@playzo.test')),
        isFalse,
      );
      expect(config.permits(Uri.parse('data:text/html,hello')), isFalse);
    },
  );

  blocTest<AccountBloc, AsyncState<Player>>(
    'logout clears local state even when offline',
    build: () {
      final account = TestAccounts();
      when(account.signOut).thenThrow(Problem.offline);
      return AccountBloc(account);
    },
    seed: () => const AsyncState(value: player),
    act: (bloc) => bloc
      ..add(SignOut())
      ..add(Played(player)),
    expect: () => [
      isA<AsyncState<Player>>().having((s) => s.busy, 'busy', true),
      isA<AsyncState<Player>>()
          .having((s) => s.value, 'cleared', isNull)
          .having((s) => s.problem, 'failure', Problem.offline),
    ],
  );

  test('slow search cannot replace results from a newer query', () async {
    final pending = Completer<Batch<Game>>();
    catalog.response = (n) =>
        n == 1 ? pending.future : Future.value(Batch([game(2)], false));
    final bloc = CatalogBloc(catalog);
    addTearDown(bloc.close);
    bloc.add(Browse(const Query(search: 'old')));
    await bloc.stream.first;
    bloc.add(Browse(const Query(search: 'new')));
    await bloc.stream.firstWhere((s) => !s.busy);
    pending.complete(Batch([game(1)], false));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.games.single.id, 2);
    expect(bloc.state.query.search, 'new');
  });

  test(
    'feed excludes seen IDs, merges a page once, keeps server ordering',
    () async {
      catalog.response = (n) async => n == 1
          ? Batch([game(3), game(1)], true)
          : Batch([game(3), game(2)], false);
      final bloc = CatalogBloc(catalog)..add(Browse());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => !s.busy);
      bloc
        ..add(LoadMore())
        ..add(LoadMore());
      await bloc.stream.firstWhere((s) => !s.busy);
      expect(bloc.state.games.map((e) => e.id), [3, 1, 2]);
      expect(catalog.queries.length, 2);
      expect(catalog.queries.last.ids, unorderedEquals([3, 1]));
      expect(catalog.queries.last.page, 1);
    },
  );

  test('linked lists stay in sync without changing the feed order', () async {
    final feed = CatalogBloc(catalog)..add(Browse());
    await feed.stream.firstWhere((s) => !s.busy);
    final search = CatalogBloc.linked(feed)
      ..add(Browse(const Query(search: 'Orbit')));
    await search.stream.firstWhere((s) => !s.busy);
    search.add(UpdateCard(game(2).mark(favorite: true)));
    final fresh = await feed.stream.first;
    expect(fresh.games[1].favorite, isTrue);
    expect(fresh.query.search, isNull);
    await search.close();
    await feed.close();
  });

  test('removing a favorite removes its card in the saved list', () async {
    final bloc = CatalogBloc(catalog)
      ..add(Browse(const Query(shelf: Shelf.favorites)));
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => !s.busy);
    bloc.add(UpdateCard(game(2)));
    expect((await bloc.stream.first).games.map((g) => g.id), [1, 3]);
  });

  test(
    'guest plays locally and a game cannot post a negative or out-of-range score',
    () async {
      final bloc = PlayBloc(
        arena,
        catalog,
        RoundQueue(),
        game(1),
        signedIn: false,
      )..add(Loaded());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.phase == Phase.playing);
      for (final body in [
        'bad JSON',
        'null',
        '{"type":"playzo:finish","score":-1}',
        '{"type":"playzo:finish","score":2001}',
        '{"type":"playzo:finish","score":"20"}',
        '{"type":"playzo:save","progress":{"level":3}}',
        '{"type":"playzo:finish","score":86}',
      ]) {
        bloc.message(body);
      }
      final end = await bloc.stream.firstWhere(
        (s) => s.phase == Phase.complete,
      );
      expect(end.result?.score, 86);
      verifyZeroInteractions(arena);
      verifyZeroInteractions(catalog);
    },
  );

  test(
    'signed round forwards progress and submits a signed score once',
    () async {
      final sig = 'd' * 64;
      when(() => arena.start(1)).thenAnswer((_) async => const Round(id: 'id'));
      when(
        () => catalog.save(1, progress: any(named: 'progress')),
      ).thenAnswer((_) async {});
      when(
        () => arena.finish('id', score: 90, signature: sig),
      ).thenAnswer((_) async => const Result(score: 90, verified: true));
      final bloc =
          PlayBloc(arena, catalog, RoundQueue(), game(1), signedIn: true)
            ..add(Loaded())
            ..add(Loaded());
      await bloc.stream.firstWhere((s) => s.phase == Phase.playing);
      bloc.message(
        jsonEncode({
          'type': 'playzo:save',
          'progress': {'x': 'a' * 17000},
        }),
      );
      bloc.message('{"type":"playzo:save","progress":{"level":4}}');
      final message = jsonEncode({
        'type': 'playzo:finish',
        'score': 90,
        'signature': sig,
      });
      bloc
        ..message(message)
        ..message(message);
      final end = await bloc.stream.firstWhere(
        (s) => s.phase == Phase.complete,
      );
      expect(end.result?.verified, isTrue);
      await bloc.close();
      verify(() => arena.start(1)).called(1);
      verify(() => arena.finish('id', score: 90, signature: sig)).called(1);
      expect(
        verify(
          () => catalog.save(1, progress: captureAny(named: 'progress')),
        ).captured,
        [
          {'level': 4},
        ],
      );
    },
  );

  test('an Original keeps playing when the connection is gone', () async {
    final original = Game(
      id: 7,
      name: 'Quiz',
      description: '',
      url: Uri.parse('https://app.example.org/originals/quiz'),
      category: category,
      original: 'quiz',
      max: 150,
    );
    when(() => arena.start(7)).thenThrow(Problem.offline);
    final bloc = PlayBloc(
      arena,
      catalog,
      RoundQueue(),
      original,
      signedIn: true,
    )..add(Loaded());
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.phase == Phase.playing);
    bloc.message('{"type":"playzo:finish","score":90}');
    final end = await bloc.stream.firstWhere((s) => s.phase == Phase.complete);
    expect(end.result?.score, 90);
    expect(end.result?.offline, isTrue);
    verifyNever(() => arena.finish(any(), score: any(named: 'score')));

    // A hosted game cannot run without the network, so its error is shown.
    when(() => arena.start(1)).thenThrow(Problem.offline);
    final hosted = PlayBloc(
      arena,
      catalog,
      RoundQueue(),
      game(1),
      signedIn: true,
    )..add(Loaded());
    addTearDown(hosted.close);
    final failed = await hosted.stream.firstWhere(
      (s) => s.phase == Phase.failed,
    );
    expect(failed.problem, Problem.offline);
  });

  test('a failed previous request never blocks the next round', () async {
    final queue = RoundQueue();
    final gate = Completer<void>();
    final calls = <String>[];
    final first = queue.schedule(() async {
      calls.add('finish');
      await gate.future;
      throw Problem.expired;
    });
    final failed = expectLater(first, throwsA(Problem.expired));
    final second = queue.schedule(() async => calls.add('start'));
    await Future<void>.delayed(Duration.zero);
    expect(calls, ['finish']);
    gate.complete();
    await failed;
    await second;
    expect(calls, ['finish', 'start']);
  });
}
