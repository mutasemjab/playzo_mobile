import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notices.dart';
import 'client.dart';

class NoticesApi implements NoticeRepository {
  NoticesApi(this.api);
  final Client api;

  PlayerNotice _parse(Json row) => PlayerNotice(
    id: row['id'] as int,
    title: row['title'] as String,
    body: row['body'] as String,
    read: row['read'] == true,
    sentAt: DateTime.parse(row['sent_at'] as String).toLocal(),
    gameId: row['game_id'] as int?,
    challengeId: row['challenge_id'] as int?,
  );

  @override
  Future<NoticePage> list({int? before}) async {
    final data = await api.request('notifications', query: {'before': ?before});
    return (
      items: (data['data'] as List).cast<Json>().map(_parse).toList(),
      more: data['more'] == true,
      unread: data['unread'] as int,
    );
  }

  @override
  Future<PlayerNotice> read(int id) async => _parse(
    (await api.request('notifications/$id/read', method: 'PUT'))['data']
        as Json,
  );

  @override
  Future<void> subscribe(
    String fid,
    String platform,
    String locale,
    bool reminders,
  ) async {
    await api.request(
      'me/push-device',
      method: 'PUT',
      body: {
        'fid': fid,
        'locale': locale,
        'platform': platform,
        'reminders': reminders,
      },
    );
  }

  @override
  Future<void> unsubscribe() async {
    await api.request('me/push-device', method: 'DELETE');
  }
}

class LocalDevicePreferences implements DevicePreferences {
  LocalDevicePreferences(this.prefs, this.host);
  final SharedPreferences prefs;
  final String host;
  String _key(int player) => 'push.$host.$player';

  @override
  bool enabled(int player) => prefs.getBool(_key(player)) ?? false;
  @override
  bool reminders(int player) =>
      prefs.getBool('${_key(player)}.challenges') ?? true;
  @override
  Future<void> save(
    int player, {
    required bool enabled,
    required bool reminders,
  }) async {
    await prefs.setBool(_key(player), enabled);
    await prefs.setBool('${_key(player)}.challenges', reminders);
  }
}
