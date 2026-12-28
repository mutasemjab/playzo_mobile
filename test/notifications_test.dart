import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:playzo/data/notices_api.dart';
import 'package:playzo/domain/notices.dart';
import 'package:playzo/features/notifications/notice_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestPush implements PushClient {
  @override
  String get platform => 'android';
  final refresh = StreamController<String>.broadcast();
  final incoming = StreamController<PushEvent>.broadcast();
  @override
  Stream<PushEvent> get messages => incoming.stream;
  @override
  Stream<String> get registrations => refresh.stream;
  final requests = <bool>[];
  int revoked = 0;
  bool denied = false;
  @override
  Future<void> initialize() async {}
  @override
  Future<String> register({required bool ask}) async {
    requests.add(ask);
    if (denied) throw PushIssue.permission;
    return 'initial';
  }

  @override
  Future<void> unregister() async {
    revoked++;
  }

  @override
  Future<void> dispose() async {
    await incoming.close();
    await refresh.close();
  }
}

class TestInbox implements NoticeRepository {
  final targets = <(String, String, bool)>[];
  bool opened = false;
  int revoked = 0;
  bool fail = false;
  PlayerNotice get notice => PlayerNotice(
    id: 4,
    title: 'Puzzle',
    body: 'Play',
    read: opened,
    sentAt: DateTime(2026),
  );
  @override
  Future<NoticePage> list({int? before}) async =>
      (items: [notice], more: false, unread: opened ? 0 : 1);
  @override
  Future<PlayerNotice> read(int id) async {
    opened = true;
    return notice;
  }

  @override
  Future<void> subscribe(
    String fid,
    String platform,
    String locale,
    bool reminders,
  ) async {
    if (fail) throw Exception();
    targets.add((fid, locale, reminders));
  }

  @override
  Future<void> unsubscribe() async {
    revoked++;
  }
}

void main() {
  late TestPush push;
  late TestInbox repo;
  late NoticeCubit center;
  Future<void> settle() => Future<void>.delayed(Duration.zero);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    push = TestPush();
    repo = TestInbox();
    center = NoticeCubit(
      repo,
      push,
      LocalDevicePreferences(await SharedPreferences.getInstance(), 'test'),
    );
    center.bind(5, 'ar');
    await settle();
  });
  tearDown(() => center.close());
  test(
    'Inbox is accessible before push consent and read state is idempotent',
    () async {
      expect(push.requests, isEmpty);
      expect(center.state.unread, 1);
      await center.read(4);
      await center.read(4);
      expect(center.state.unread, 0);
      expect(center.state.items.single.read, isTrue);
      center.bind(null, 'ar');
      expect(center.state.items, isEmpty);
      expect(await center.read(4), isNull);
    },
  );
  test(
    'Explicit consent, locale changes, rotation, reminder toggle and opt-out',
    () async {
      await center.setPush(true);
      expect(push.requests, [true]);
      expect(repo.targets.single, ('initial', 'ar', true));
      await center.setReminders(false);
      center.bind(5, 'en');
      await settle();
      expect(repo.targets.last, ('initial', 'en', false));
      push.refresh.add('next');
      await settle();
      expect(repo.targets.last, ('next', 'en', false));
      await center.setPush(false);
      expect(push.revoked, 1);
      expect(repo.revoked, 1);
      push.refresh.add('late');
      await settle();
      expect(repo.targets.last.$1, 'next');
      expect(center.state.push, isFalse);
    },
  );
  test(
    'Denied permission and server failures do not enable notifications',
    () async {
      push.denied = true;
      await center.setPush(true);
      expect(center.state.issue, PushIssue.permission);
      expect(center.state.push, isFalse);
      expect(repo.targets, isEmpty);
      push.denied = false;
      repo.fail = true;
      await center.setPush(true);
      expect(center.state.issue, PushIssue.connection);
      expect(center.state.push, isFalse);
    },
  );
  test(
    'Notifications are isolated across sessions and opens are forwarded',
    () async {
      final received = <PushEvent>[];
      final stream = center.actions.listen(received.add);
      await center.setPush(true);
      push.incoming.add((id: 4, opened: true));
      await settle();
      expect(received.single.id, 4);
      center.bind(6, 'ar');
      push.incoming.add((id: 4, opened: true));
      await settle();
      expect(received, hasLength(1));
      expect(push.revoked, 1);
      expect(center.state.push, isFalse);
      await stream.cancel();
    },
  );
}
