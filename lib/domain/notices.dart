class PlayerNotice {
  const PlayerNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.read,
    this.gameId,
    this.challengeId,
  });

  final int id;
  final String title, body;
  final DateTime sentAt;
  final bool read;
  final int? gameId, challengeId;
}

typedef NoticePage = ({List<PlayerNotice> items, int unread, bool more});
typedef PushEvent = ({int id, bool opened});

abstract interface class NoticeRepository {
  Future<NoticePage> list({int? before});
  Future<PlayerNotice> read(int id);
  Future<void> subscribe(
    String fid,
    String platform,
    String locale,
    bool reminders,
  );
  Future<void> unsubscribe();
}

enum PushIssue { permission, configuration, connection }

abstract interface class PushClient {
  String? get platform;
  Stream<PushEvent> get messages;
  Stream<String> get registrations;
  Future<void> initialize();
  Future<String> register({required bool ask});
  Future<void> unregister();
  Future<void> dispose();
}

abstract interface class DevicePreferences {
  bool enabled(int player);
  bool reminders(int player);
  Future<void> save(
    int player, {
    required bool enabled,
    required bool reminders,
  });
}
