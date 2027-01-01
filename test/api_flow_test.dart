import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:playzo/core/environment.dart';
import 'package:playzo/data/accounts_api.dart';
import 'package:playzo/data/arena_api.dart';
import 'package:playzo/data/catalog_api.dart';
import 'package:playzo/data/client.dart';
import 'package:playzo/data/notices_api.dart';
import 'package:playzo/data/studio_api.dart';
import 'package:playzo/domain/models.dart';

class _TestVault implements TokenVault {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String? token) async => value = token;
}

void main() {
  const base = String.fromEnvironment('PLAYZO_E2E');
  if (base.isEmpty) return;
  test(
    'mobile API contract on a disposable Laravel database',
    () async {
      // This test writes to an isolated, explicitly selected local server only.
      final uri = Uri.parse(base);
      expect(uri.host, '127.0.0.1');
      expect(uri.port, 8116);
      final env = Environment(uri, local: true);
      final vault = _TestVault();
      final client = Client(env, vault, () => 'ar');
      addTearDown(client.dispose);
      final accounts = AccountsApi(client);
      final catalog = CatalogApi(client);
      final arena = ArenaApi(client);
      final studio = StudioApi(client);
      expect(await accounts.restore(), isNull);
      final categories = await catalog.categories();
      expect(categories.length, greaterThanOrEqualTo(3));
      final feed = await catalog.list(Shelf.feed);
      final originals = await catalog.list(Shelf.originals);
      final moreOriginals = await catalog.list(Shelf.originals, page: 2);
      expect(originals.items.length + moreOriginals.items.length, 27);
      final game = [
        ...originals.items,
        ...moreOriginals.items,
      ].firstWhere((g) => g.original == 'quiz');
      expect(feed.items, isNotEmpty);
      expect(
        (await catalog.list(
          Shelf.feed,
          search: 'Parking Master',
        )).items.single.external,
        isTrue,
      );
      expect(env.permits(game.url), isTrue);
      final page = await catalog.details(game.id);
      expect(page.game.id, game.id);
      final more = await catalog.list(
        Shelf.feed,
        exclude: [game.id, feed.items.last.id],
      );
      expect(more.items.map((e) => e.id), isNot(contains(game.id)));
      await catalog.list(Shelf.trending);
      await catalog.list(Shelf.everyone);
      expect((await arena.competitions(1)).items, isNotEmpty);

      final email =
          'flutter${DateTime.now().microsecondsSinceEpoch}@example.org';
      const password = 'Playzo-test-3094';
      final phone =
          '079${(DateTime.now().microsecondsSinceEpoch % 10000000).toString().padLeft(7, '0')}';
      final sent = await accounts.sendCode(email, VerificationPurpose.register);
      expect(sent.digits, 4);
      final registration = await accounts.verify(
        email,
        VerificationPurpose.register,
        '1111',
      );
      final user = await accounts.register(
        name: 'Flutter QA',
        email: email,
        password: password,
        phone: phone,
        region: 'JO',
        ticket: registration.ticket,
      );
      final notices = NoticesApi(client);
      expect((await notices.list()).items, isEmpty);
      await notices.subscribe('c0123456789ABCDEFGHIJK', 'android', 'ar', true);
      await notices.subscribe('c0123456789ABCDEFGHIJK', 'android', 'en', false);
      await notices.unsubscribe();
      expect(user.phone, '+962${phone.substring(1)}');
      expect((await accounts.restore())?.id, user.id);
      final edited = await accounts.update(
        name: 'Test Player',
        categories: {game.category.id},
      );
      expect(edited.interests, {game.category.id});
      await catalog.save(
        game.id,
        rating: 4,
        favorite: true,
        progress: {'stage': 3},
      );
      final favorite = (await catalog.list(Shelf.favorites)).items.single;
      expect(favorite.favorite, isTrue);
      expect(favorite.mine, 4);
      final round = await arena.start(game.id);
      expect(round.progress, {'stage': 3});
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(await arena.pulse(round.id!), isNull);
      final result = await arena.finish(round.id!, score: 135);
      expect(result.profile?.dailyOriginals, 1);
      expect(result.best, 135);
      expect((await catalog.list(Shelf.recent)).items.single.id, game.id);
      expect(result.profile?.id, user.id);
      await expectLater(
        arena.finish(round.id!, score: 136),
        throwsA(Problem.conflict),
      );
      final ranking = await arena.ranking(game.id, country: 'JO');
      expect(ranking.items.map((e) => e.score), contains(135));
      final share = await catalog.share(game.id, sessionId: result.sessionId);
      final code = env.inviteCode(share.url)!;
      final invitation = await catalog.invite(code);
      expect(invitation.challenge!.target, 136);
      final friend = await arena.start(
        game.id,
        challengeId: invitation.challenge!.id,
        code: code,
      );
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect((await arena.finish(friend.id!, score: 145)).won, isTrue);

      final image = await File('assets/art/mark.png').readAsBytes();
      final draft = Submission(
        name: 'QA Orbit',
        description: 'A game for an isolated contract test.',
        url: 'https://example.org/games/orbit',
        categoryId: game.category.id,
        target: 50,
        max: 2000,
        signed: true,
        image: (bytes: image, name: 'orbit.png'),
      );
      await studio.submit(draft);
      final item = (await studio.games(1)).items.single;
      expect(item.status, 'pending');
      expect((await studio.analytics(item.id!)).players, 0);
      expect(await studio.key(item.id!), isNotEmpty);
      await studio.submit(
        Submission(
          id: item.id,
          name: 'QA Updated',
          description: item.description,
          url: item.url,
          categoryId: item.categoryId,
          target: 55,
          max: 2000,
          signed: true,
        ),
      );
      expect((await studio.games(1)).items.single.name, 'QA Updated');
      await accounts.signOut();
      expect(vault.value, isNull);
      expect(
        (await accounts.signIn(phone, password, region: 'JO')).id,
        user.id,
      );
      await accounts.signOut();
      await accounts.sendCode(email, VerificationPurpose.reset);
      final reset = await accounts.verify(
        email,
        VerificationPurpose.reset,
        '1111',
      );
      expect(reset.needsPhone, isFalse);
      await accounts.resetPassword(
        email: email,
        password: 'Updated-test-2026',
        ticket: reset.ticket,
      );
      expect(
        (await accounts.signIn(phone, 'Updated-test-2026', region: 'JO')).id,
        user.id,
      );
      await accounts.signOut();
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
