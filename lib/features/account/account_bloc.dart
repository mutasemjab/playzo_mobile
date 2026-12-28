import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../core/async_state.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

sealed class AccountEvent {}

final class Restore extends AccountEvent {}

final class Authenticated extends AccountEvent {
  Authenticated(this.player);
  final Player player;
}

final class EditPlayer extends AccountEvent {
  EditPlayer({this.name, this.country, this.interests, this.title});
  final String? name, country, title;
  final Set<int>? interests;
}

final class SignOut extends AccountEvent {}

final class SessionExpired extends AccountEvent {}

final class Played extends AccountEvent {
  Played(this.player);
  final Player player;
}

class AccountBloc extends Bloc<AccountEvent, AsyncState<Player>> {
  AccountBloc(this._repo) : super(const AsyncState(busy: true)) {
    on<AccountEvent>(_apply, transformer: sequential());
    _expired = _repo.expired.listen((_) => add(SessionExpired()));
  }
  final Accounts _repo;
  late final StreamSubscription<void> _expired;

  Future<void> _apply(
    AccountEvent event,
    Emitter<AsyncState<Player>> emit,
  ) async {
    final current = state.value;
    if (event is Played) {
      if (current?.id == event.player.id) emit(AsyncState(value: event.player));
      return;
    }
    if (event is SessionExpired) {
      emit(const AsyncState(problem: Problem.expired));
      return;
    }
    emit(AsyncState(busy: true, value: current));
    try {
      Player? next;
      switch (event) {
        case Restore():
          next = await _repo.restore();
        case Authenticated():
          next = event.player;
        case EditPlayer():
          next = await _repo.update(
            name: event.name,
            country: event.country,
            categories: event.interests,
            title: event.title,
          );
        case SignOut():
          await _repo.signOut();
        default:
          return;
      }
      emit(AsyncState(value: next));
    } catch (e) {
      emit(
        AsyncState(
          value: event is SignOut || e == Problem.expired ? null : current,
          problem: problemOf(e),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _expired.cancel();
    return super.close();
  }
}
