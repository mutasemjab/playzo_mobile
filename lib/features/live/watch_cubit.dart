import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/packaged_catalog.dart';
import '../../domain/models.dart';
import '../../domain/peer_link.dart';
import '../../domain/repositories.dart';
import 'conversation.dart';

enum WatchPhase { waiting, watching, declined, busy, failed, ended }

class WatchState {
  const WatchState(this.phase, {this.game, this.talk});
  final WatchPhase phase;
  final Conversation? talk;

  /// The Original on the host's screen, or null between games.
  final String? game;
}

class WatchCubit extends Cubit<WatchState> {
  WatchCubit(
    this._live,
    this._link,
    this.player, {
    this.pause = const Duration(milliseconds: 2500),
  }) : super(const WatchState(WatchPhase.waiting));
  final Live _live;
  final PeerLink _link;
  final LivePlayer player;
  final Duration pause;
  final _frames = StreamController<String>.broadcast();
  String? _id, _last;

  /// Messages for a mirroring game surface.
  Stream<String> get frames => _frames.stream;
  bool get _over => isClosed || state.phase.index > WatchPhase.watching.index;

  Future<void> start() async {
    try {
      final offer = await _link.offer();
      if (_over) return;
      final id = _id = await _live.ask(player.id, offer);
      if (_over) return _tell(id);
      final answer = await _answer(id);
      if (answer == null || _over) return;
      await _link.accept(answer);
      _link.messages.listen(_receive);
      await _link.opened.timeout(const Duration(seconds: 20));
      if (_over) return;
      unawaited(_link.closed.then((_) => _end(WatchPhase.ended)));
      emit(
        WatchState(
          WatchPhase.watching,
          game: state.game,
          talk: Conversation(_link),
        ),
      );
    } catch (error) {
      await _end(switch (error) {
        Problem.conflict => WatchPhase.busy,
        Problem.missing => WatchPhase.declined,
        _ => WatchPhase.failed,
      });
    }
  }

  Future<String?> _answer(String id) async {
    // A request expires on the server after a minute.
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(pause);
      if (_over) return null;
      try {
        final watch = await _live.watch(id);
        if (watch.status == 'accepted') return watch.answer;
        if (watch.status != 'pending') break;
      } on Problem catch (problem) {
        if (problem != Problem.offline) rethrow;
      }
    }
    await _end(WatchPhase.declined);
    return null;
  }

  void _receive(Map<String, dynamic> message) {
    if (_over) return;
    switch (message) {
      // Another device sent this. The mirror keeps inert markup only.
      case {
            't': 'frame',
            'g': final String game,
            'h': final String html,
            'r': final bool rtl,
          }
          when Originals.labels.containsKey(game) && html.length <= 16000:
        _last = jsonEncode({'type': 'playzo:mirror', 'html': html, 'rtl': rtl});
        if (state.game != game) {
          emit(WatchState(state.phase, game: game, talk: state.talk));
        }
        _frames.add(_last!);
      case {'t': 'idle'}:
        emit(WatchState(state.phase, talk: state.talk));
      case {'t': 'bye'}:
        _end(WatchPhase.ended);
    }
  }

  void _tell(String id, {bool report = false}) =>
      _live.decide(id, 'ended', report: report).ignore();

  Future<void> _end(WatchPhase phase, {bool report = false}) async {
    if (_over) return;
    final talk = state.talk;
    emit(WatchState(phase));
    // A declined request is already closed on the server.
    if (_id case final String id when phase != WatchPhase.declined) {
      _tell(id, report: report);
    }
    _link.send({'t': 'bye'});
    await talk?.close();
    await _link.close();
  }

  /// A mirror that just opened shows the current board at once.
  void replay() {
    if (_last case final String frame when !_over) _frames.add(frame);
  }

  Future<void> leave({bool report = false}) =>
      _end(WatchPhase.ended, report: report);

  @override
  Future<void> close() async {
    await leave();
    await _frames.close();
    return super.close();
  }
}
