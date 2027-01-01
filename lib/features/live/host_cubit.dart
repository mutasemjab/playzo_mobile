import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models.dart';
import '../../domain/peer_link.dart';
import '../../domain/repositories.dart';
import 'conversation.dart';

enum Seat { empty, asking, joining, watching }

class HostState {
  const HostState([this.seat = Seat.empty, this.request, this.talk]);
  final Seat seat;
  final WatchRequest? request;
  final Conversation? talk;
}

/// The single viewer seat next to the player. It outlives individual games.
class HostCubit extends Cubit<HostState> {
  HostCubit(this._live, this._connect) : super(const HostState());
  final Live _live;
  final LinkFactory _connect;
  PeerLink? _link;

  /// Reported with every heartbeat. The server ends a watch it does not see.
  String? get watchId =>
      state.seat.index >= Seat.joining.index ? state.request?.id : null;

  void pulsed(WatchRequest? request) {
    if (isClosed || state.seat.index >= Seat.joining.index) return;
    if (request?.id == state.request?.id) return;
    emit(request == null ? const HostState() : HostState(Seat.asking, request));
  }

  /// Returns false when the connection could not be made.
  Future<bool> accept() async {
    final request = state.request;
    if (request == null || state.seat != Seat.asking) return true;
    final link = _link = _connect(request.connection);
    emit(HostState(Seat.joining, request));
    try {
      final answer = await link.answer(request.offer);
      if (_link != link) return true;
      await _live.decide(request.id, 'accepted', answer: answer);
      await link.opened.timeout(const Duration(seconds: 20));
      if (_link != link) return true;
      unawaited(
        link.closed.then((_) {
          if (_link == link) remove();
        }),
      );
      link.messages.listen((message) {
        if (message['t'] == 'bye' && _link == link) remove();
      });
      link.send({'t': 'idle'});
      emit(HostState(Seat.watching, request, Conversation(link)));
      return true;
    } catch (_) {
      if (_link != link) return true;
      await remove();
      return false;
    }
  }

  void frame(String game, String html, bool rtl) {
    if (state.seat == Seat.watching) {
      _link?.send({'t': 'frame', 'g': game, 'h': html, 'r': rtl});
    }
  }

  void idle() {
    if (state.seat == Seat.watching) _link?.send({'t': 'idle'});
  }

  /// Declines a request or removes the viewer.
  Future<void> remove({bool report = false}) async {
    final before = state;
    final link = _link;
    _link = null;
    if (before.request == null) return;
    if (!isClosed) emit(const HostState());
    link?.send({'t': 'bye'});
    await before.talk?.close();
    try {
      await _live.decide(
        before.request!.id,
        before.seat == Seat.asking ? 'declined' : 'ended',
        report: report,
      );
    } catch (_) {
      // The next heartbeat ends it on the server.
    } finally {
      await link?.close();
    }
  }

  @override
  Future<void> close() async {
    await remove();
    return super.close();
  }
}
