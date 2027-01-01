import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../../core/async_state.dart';
import '../live/host_cubit.dart';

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
    this.host,
    this.live = false,
  }) : super(const PlayState(Phase.loading)) {
    on<PlayEvent>(_handle, transformer: sequential());
  }

  /// A preloaded game waits here until it is on screen.
  void arm() =>
      _timer ??= Timer(Duration(seconds: game.original == null ? 45 : 18), () {
        if (state.phase == Phase.loading) add(GameError(Problem.timeout));
      });
  final Arena arena;
  final Catalog catalog;
  final RoundQueue queue;
  final Game game;
  final Challenge? challenge;
  final String? code;
  final bool signedIn;
  final HostCubit? host;

  /// Other players may ask to watch this round.
  final bool live;
  Timer? _timer;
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
        case 'playzo:frame':
          final html = msg['html'];
          if (game.original case final String slug
              when html is String && state.phase == Phase.playing) {
            host?.frame(slug, html, msg['rtl'] == true);
          }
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
          _timer?.cancel();
          emit(const PlayState(Phase.starting));
          final round = signedIn ? await _start() : const Round();
          if (emit.isDone || _leaving) {
            if (round.id case final String id) _endEarly(id);
            return;
          }
          if (round.id case final String id) {
            // A watch request reaches the player with the next heartbeat.
            _pulse = Timer.periodic(Duration(seconds: live ? 8 : 15), (_) {
              if (!_leaving && state.phase == Phase.playing) {
                unawaited(_beat(id));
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
          final id = state.round?.id, offline = state.round?.offline ?? false;
          _pulse?.cancel();
          emit(const PlayState(Phase.submitting));
          final result = id == null
              ? Result(
                  score: event.score,
                  offline: offline,
                  won: challenge == null
                      ? null
                      : event.score >= challenge!.target,
                )
              : await _submit(id, event);
          emit(PlayState(Phase.complete, result: result));
        case Leave():
          _release();
          emit(const PlayState(Phase.closed));
      }
    } catch (e) {
      if (!emit.isDone) emit(PlayState(Phase.failed, problem: problemOf(e)));
    }
  }

  // Originals are packaged with the app, so a lost connection never stops them.
  bool get _packaged => game.original != null && challenge == null;

  Future<Round> _start() async {
    final request = queue.schedule(
      () => arena.start(
        game.id,
        challengeId: challenge?.id,
        code: code,
        live: live,
      ),
    );
    if (!_packaged) return request;
    try {
      return await request.timeout(const Duration(seconds: 4));
    } on TimeoutException {
      request.then<void>((round) {
        if (round.id case final String id) _endEarly(id);
      }, onError: (Object _) {});
    } on Problem catch (problem) {
      if (problem != Problem.offline && problem != Problem.server) rethrow;
    }
    return const Round(offline: true);
  }

  Future<Result> _submit(String id, Finish event) async {
    try {
      return await queue.schedule(
        () => arena.finish(id, score: event.score, signature: event.signature),
      );
    } on Problem catch (problem) {
      if (!_packaged || problem != Problem.offline) rethrow;
      return Result(score: event.score, offline: true);
    }
  }

  Future<void> _beat(String id) async {
    try {
      final request = await arena.pulse(id, watchId: host?.watchId);
      if (!_leaving) host?.pulsed(request);
    } catch (_) {
      // The next heartbeat retries.
    }
  }

  void _endEarly(String id) {
    unawaited(
      queue
          .schedule(() => arena.pulse(id, leave: true))
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  void _release() {
    if (_leaving) return;
    _leaving = true;
    _pulse?.cancel();
    if (live) host?.idle();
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
    _timer?.cancel();
    _release();
    return super.close();
  }
}
