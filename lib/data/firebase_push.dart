import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../domain/notices.dart';

class FirebasePush implements PushClient {
  final _events = StreamController<PushEvent>.broadcast();
  final _ids = StreamController<String>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  FirebaseMessaging? _messaging;
  final _seen = <String>{};
  Completer<String>? _pending;

  @override
  String? get platform => kIsWeb
      ? null
      : switch (defaultTargetPlatform) {
          TargetPlatform.android => 'android',
          TargetPlatform.iOS => 'ios',
          _ => null,
        };
  @override
  Stream<PushEvent> get messages => _events.stream;
  @override
  Stream<String> get registrations => _ids.stream;

  void _event(RemoteMessage message, bool opened) {
    final id = int.tryParse(message.data['notice_id']?.toString() ?? '');
    if (_events.isClosed || id == null || id < 1 || !_seen.add('$id/$opened')) {
      return;
    }
    if (_seen.length > 80) _seen.remove(_seen.first);
    _events.add((id: id, opened: opened));
  }

  @override
  Future<void> initialize() async {
    if (platform == null || _messaging != null) return;
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      final fcm = FirebaseMessaging.instance;
      if (_ids.isClosed) return;
      _subscriptions.addAll([
        FirebaseMessaging.onMessage.listen((m) => _event(m, false)),
        FirebaseMessaging.onMessageOpenedApp.listen((m) => _event(m, true)),
        fcm.onRegistered.listen(
          (fid) {
            final pending = _pending;
            if (pending != null && !pending.isCompleted) {
              pending.complete(fid);
            } else if (!_ids.isClosed) {
              _ids.add(fid);
            }
          },
          onError: (Object _) {
            final pending = _pending;
            if (pending != null && !pending.isCompleted) {
              pending.completeError(PushIssue.connection);
            }
          },
        ),
      ]);
      _messaging = fcm;
      final first = await fcm.getInitialMessage();
      if (first != null) _event(first, true);
    } catch (_) {
      throw PushIssue.configuration;
    }
  }

  @override
  Future<String> register({required bool ask}) async {
    await initialize();
    final fcm = _messaging;
    if (fcm == null) throw PushIssue.configuration;
    final settings = ask
        ? await fcm.requestPermission()
        : await fcm.getNotificationSettings();
    if (![
      AuthorizationStatus.authorized,
      AuthorizationStatus.provisional,
    ].contains(settings.authorizationStatus)) {
      throw PushIssue.permission;
    }
    if (platform == 'ios') {
      for (var i = 0; await fcm.getAPNSToken() == null; i++) {
        if (i >= 15) throw PushIssue.connection;
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    }
    // onRegistered must be listening before register(), including when a known FID is reused.
    final pending = _pending = Completer<String>();
    try {
      final results = await Future.wait<Object?>([
        pending.future,
        fcm.register().then<Object?>((_) => null),
      ], eagerError: true).timeout(const Duration(seconds: 18));
      return results.first! as String;
    } finally {
      _pending = null;
    }
  }

  @override
  Future<void> unregister() async {
    await _messaging?.unregister().timeout(const Duration(seconds: 8));
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _events.close();
    await _ids.close();
  }
}
