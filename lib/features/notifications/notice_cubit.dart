import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/notices.dart';

class NoticeState {
  const NoticeState({
    this.items = const [],
    this.unread = 0,
    this.more = false,
    this.loading = false,
    this.failed = false,
    this.push = false,
    this.reminders = true,
    this.saving = false,
    this.issue,
  });
  final List<PlayerNotice> items;
  final int unread;
  final bool more, loading, failed, push, reminders, saving;
  final PushIssue? issue;

  NoticeState mailbox({
    List<PlayerNotice>? items,
    int? unread,
    bool? more,
    bool loading = false,
    bool failed = false,
  }) => NoticeState(
    items: items ?? this.items,
    unread: unread ?? this.unread,
    more: more ?? this.more,
    loading: loading,
    failed: failed,
    push: push,
    reminders: reminders,
    saving: saving,
    issue: issue,
  );

  NoticeState device({
    bool? push,
    bool? reminders,
    bool saving = false,
    PushIssue? issue,
  }) => NoticeState(
    items: items,
    unread: unread,
    more: more,
    loading: loading,
    failed: failed,
    push: push ?? this.push,
    reminders: reminders ?? this.reminders,
    saving: saving,
    issue: issue,
  );
}

class NoticeCubit extends Cubit<NoticeState> {
  NoticeCubit(this._repository, this._push, this._prefs)
    : super(const NoticeState()) {
    _events = _push.messages.listen((event) async {
      if (_user == null || !state.push) return;
      final version = _version;
      if (!event.opened) await refresh();
      if (_valid(version)) _actions.add(event);
    });
    _registrations = _push.registrations.listen((fid) {
      if (_user != null && state.push) _sync(fid: fid);
    });
  }

  final NoticeRepository _repository;
  final PushClient _push;
  final DevicePreferences _prefs;
  late final StreamSubscription<PushEvent> _events;
  late final StreamSubscription<String> _registrations;
  final _actions = StreamController<PushEvent>.broadcast();
  Stream<PushEvent> get actions => _actions.stream;
  bool get supportsPush => _push.platform != null;
  int? _user;
  int _version = 0, _request = 0;
  String _locale = 'ar';
  Future<void> _tail = Future.value();
  bool _valid(int version) => !isClosed && version == _version;

  void bind(int? player, String locale) {
    if (_user == player && _locale == locale) return;
    if (_user != null && _user != player && state.push) {
      _tail = _tail.then((_) => _push.unregister()).catchError((Object _) {});
    }
    _version++;
    _user = player;
    _locale = locale;
    emit(
      NoticeState(
        push: player != null && supportsPush && _prefs.enabled(player),
        reminders: player == null || _prefs.reminders(player),
      ),
    );
    if (player != null) resume();
  }

  void resume() {
    if (_user == null) return;
    if (!state.loading) unawaited(refresh());
    if (state.push && !state.saving) _sync();
  }

  Future<void> refresh({bool more = false}) async {
    if (_user == null || (more && (state.loading || !state.more))) return;
    final version = _version, request = ++_request;
    emit(state.mailbox(loading: true));
    try {
      final page = await _repository.list(
        before: more ? state.items.last.id : null,
      );
      if (_valid(version) && request == _request) {
        emit(
          state.mailbox(
            items: [if (more) ...state.items, ...page.items],
            unread: page.unread,
            more: page.more,
          ),
        );
      }
    } catch (_) {
      if (_valid(version) && request == _request) {
        emit(state.mailbox(failed: true));
      }
    }
  }

  Future<PlayerNotice?> read(int id) async {
    if (_user == null) return null;
    final version = _version;
    final notice = await _repository.read(id);
    if (!_valid(version)) return null;
    final unread = state.items.any((i) => i.id == id && !i.read);
    emit(
      state.mailbox(
        items: [
          for (final i in state.items)
            if (i.id == id) notice else i,
        ],
        unread: unread && state.unread > 0 ? state.unread - 1 : state.unread,
        more: state.more,
      ),
    );
    if (!unread) unawaited(refresh());
    return notice;
  }

  Future<void> setPush(bool enabled) => _sync(toggle: enabled);
  Future<void> setReminders(bool enabled) => _sync(reminders: enabled);

  // Serialize platform callbacks and user actions so an old refresh cannot undo opt-out.
  Future<void> _sync({String? fid, bool? toggle, bool? reminders}) {
    final version = _version;
    return _tail = _tail.then((_) async {
      final player = _user, platform = _push.platform;
      if (player == null || platform == null || !_valid(version)) return;
      final enabled = toggle ?? state.push;
      if (!enabled && toggle == null) return;
      final automatic = reminders ?? state.reminders;
      emit(state.device(saving: true));
      try {
        if (enabled) {
          final id = fid ?? await _push.register(ask: toggle == true);
          if (!_valid(version)) return;
          await _repository.subscribe(id, platform, _locale, automatic);
        } else {
          await _repository.unsubscribe();
          try {
            await _push.unregister();
          } catch (_) {
            /* The session registration is already removed. */
          }
        }
        await _prefs.save(player, enabled: enabled, reminders: automatic);
        if (_valid(version)) {
          emit(state.device(push: enabled, reminders: automatic));
        }
      } catch (e) {
        if (!_valid(version)) return;
        if (e == PushIssue.permission && state.push) {
          try {
            await _repository.unsubscribe();
            await _prefs.save(player, enabled: false, reminders: automatic);
          } catch (_) {
            if (_valid(version)) {
              emit(state.device(issue: PushIssue.connection));
            }
            return;
          }
        }
        if (_valid(version)) {
          emit(
            state.device(
              push: e == PushIssue.permission ? false : state.push,
              issue: e is PushIssue ? e : PushIssue.connection,
            ),
          );
        }
      }
    });
  }

  @override
  Future<void> close() async {
    _version++;
    await _events.cancel();
    await _registrations.cancel();
    await _actions.close();
    await _push.dispose();
    return super.close();
  }
}
