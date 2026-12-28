import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../../core/async_state.dart';

enum Phase { loading, starting, playing, submitting, complete, failed, closed }

class PlayState {
  const PlayState(this.phase, {this.round, this.result, this.problem});
  final Phase phase;
  final Round? round;
  final Result? result;
  final Problem? problem;
}

sealed class PlayEvent {}

final class Loaded extends PlayEvent {}

final class GameError extends PlayEvent {
  GameError([this.error = Problem.unsupported]);
  final Problem error;
}

final class Finish extends PlayEvent {
  Finish(this.score, this.signature);
  final int score;
  final String? signature;
}

final class Save extends PlayEvent {
  Save(this.progress);
  final Object progress;
}

final class Leave extends PlayEvent {}

// The server permits a single open round. Serialize termination and the next
// start across routes, including when the user swipes during an HTTP request.
class RoundQueue {
  Future<void> _tail = Future.value();
  Future<T> schedule<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

class PlayBloc extends Bloc<PlayEvent, PlayState> {
  PlayBloc(
    this.arena,
    this.catalog,
    this.queue,
    this.game, {
    required this.signedIn,
    this.challenge,
    this.code,
  }) : super(const PlayState(Phase.loading)) {
    on<PlayEvent>(_handle, transformer: sequential());
    _timer = Timer(const Duration(seconds: 18), () {
      if (state.phase == Phase.loading) add(GameError(Problem.timeout));
    });
  }
  final Arena arena;
  final Catalog catalog;
  final RoundQueue queue;
  final Game game;
  final Challenge? challenge;
  final String? code;
  final bool signedIn;
  late final Timer _timer;
  Timer? _pulse;
  final _elapsed = Stopwatch();
  bool _leaving = false;

  void message(String text) {
    if (isClosed || game.external || text.length > 32768) return;
    try {
      final msg = jsonDecode(text);
      if (msg is! Map) return;
      switch (msg['type']) {
        case 'playzo:error':
          add(GameError());
        case 'playzo:save':
          final value = msg['progress'];
          if ((value is Map || value is List) &&
              utf8.encode(jsonEncode(value)).length <= 16384) {
            add(Save(value));
          }
        case 'playzo:finish':
          final score = msg['score'];
          final sig = msg['signature'];
          if (score is int &&
              score >= 0 &&
              score <= game.max &&
              (sig == null || (sig is String && sig.length == 64))) {
            add(Finish(score, sig));
          }
      }
    } on FormatException {
      return;
    }
  }

  Future<void> _handle(PlayEvent event, Emitter<PlayState> emit) async {
    try {
      switch (event) {
        case GameError():
          if (state.phase == Phase.loading || state.phase == Phase.playing) {
            _release();
            emit(PlayState(Phase.failed, problem: event.error));
          }
        case Loaded():
          if (state.phase != Phase.loading || _leaving) return;
          _timer.cancel();
          emit(const PlayState(Phase.starting));
          final round = signedIn
              ? await queue.schedule(
                  () => arena.start(
                    game.id,
                    challengeId: challenge?.id,
                    code: code,
                  ),
                )
              : const Round();
          if (emit.isDone || _leaving) {
            if (round.id case final String id) _endEarly(id);
            return;
          }
          if (round.id case final String id) {
            _pulse = Timer.periodic(const Duration(seconds: 15), (_) {
              if (!_leaving && state.phase == Phase.playing) {
                unawaited(arena.pulse(id).catchError((Object _) {}));
              }
            });
          }
          _elapsed.start();
          emit(PlayState(Phase.playing, round: round));
        case Save():
          if (state.phase == Phase.playing && signedIn) {
            try {
              await catalog.save(game.id, progress: event.progress);
            } catch (e) {
              emit(
                PlayState(
                  Phase.playing,
                  round: state.round,
                  problem: problemOf(e),
                ),
              );
            }
          }
        case Finish():
          if (state.phase != Phase.playing || _leaving) return;
          final id = state.round?.id;
          _pulse?.cancel();
          emit(const PlayState(Phase.submitting));
          final result = id == null
              ? Result(
                  score: event.score,
                  won: challenge == null
                      ? null
                      : event.score >= challenge!.target,
                )
              : await queue.schedule(
                  () => arena.finish(
                    id,
                    score: event.score,
                    signature: event.signature,
                  ),
                );
          emit(PlayState(Phase.complete, result: result));
        case Leave():
          _release();
          emit(const PlayState(Phase.closed));
      }
    } catch (e) {
      if (!emit.isDone) emit(PlayState(Phase.failed, problem: problemOf(e)));
    }
  }

  void _endEarly(String id) {
    unawaited(
      queue
          .schedule(() => arena.pulse(id, leave: true))
          .catchError((Object _) {}),
    );
  }

  void _release() {
    if (_leaving) return;
    _leaving = true;
    _pulse?.cancel();
    final id = state.round?.id;
    if (id == null || state.phase != Phase.playing) return;
    if (challenge != null || _elapsed.elapsed.inSeconds < 1) {
      _endEarly(id);
    } else {
      unawaited(
        queue
            .schedule(() => arena.finish(id))
            .then<void>((_) {}, onError: (Object _) {}),
      );
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    _release();
    return super.close();
  }
}
