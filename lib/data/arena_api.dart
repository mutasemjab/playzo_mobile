import '../domain/models.dart';
import '../domain/repositories.dart';
import 'client.dart';
import 'mappers.dart';

class ArenaApi implements Arena {
  ArenaApi(this.api);
  final Client api;
  @override
  Future<Batch<Challenge>> competitions(int page) async => batch(
    await api.request('challenges', query: {'page': page}),
    challengeFrom,
  );
  @override
  Future<Batch<Entry>> ranking(
    int gameId, {
    int? challengeId,
    String? country,
    String? code,
    int page = 1,
  }) async {
    final r = await api.request(
      'games/$gameId/leaderboard',
      query: {
        'page': page,
        'challenge_id': ?challengeId,
        'country': ?country,
        'code': ?code,
      },
    );
    return batch(
      r,
      (row) => Entry(
        number(row['rank']),
        row['name'],
        row['title'],
        number(row['score']),
      ),
    );
  }

  @override
  Future<Round> start(
    int gameId, {
    int? challengeId,
    String? code,
    bool live = false,
  }) async {
    final r = await api.request(
      'games/$gameId/sessions',
      method: 'POST',
      body: {'challenge_id': ?challengeId, 'code': ?code, 'live': live},
    );
    final data = r['data'] as Json;
    return Round(
      id: data['id'],
      expires: DateTime.parse(data['expires_at']),
      progress: data['progress'],
    );
  }

  @override
  Future<WatchRequest?> pulse(
    String sessionId, {
    bool leave = false,
    String? watchId,
  }) async {
    final r = await api.request(
      'sessions/$sessionId/pulse',
      method: 'POST',
      body: {'leave': leave, if (!leave) 'watch_id': watchId},
    );
    final watch = r['watch'] as Json?;
    return watch == null
        ? null
        : WatchRequest(
            watch['id'],
            watch['name'],
            watch['offer'],
            serversFrom(watch['connection']),
          );
  }

  @override
  Future<Result> finish(
    String sessionId, {
    int? score,
    String? signature,
  }) async {
    final r = await api.request(
      'sessions/$sessionId/finish',
      method: 'POST',
      body: {'score': ?score, 'signature': ?signature},
    );
    final data = r['data'] as Json;
    int total(String key) => decodeList(
      data['rewards'],
      (reward) => number(reward[key]),
    ).fold(0, (a, b) => a + b);
    return Result(
      score: number(data['score']),
      sessionId: sessionId,
      best: data['best_score'],
      won: data['challenge_won'],
      profile: playerFrom(data['profile']),
      verified: data['verified'] == true,
      xp: total('xp'),
      coins: total('coins'),
    );
  }
}
