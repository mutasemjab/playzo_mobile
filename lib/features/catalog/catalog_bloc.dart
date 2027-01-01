import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../../core/async_state.dart';

class Query {
  const Query({this.shelf = Shelf.feed, this.category, this.search});
  final Shelf shelf;
  final int? category;
  final String? search;
}

class CatalogState {
  const CatalogState({
    this.query = const Query(),
    this.games = const [],
    this.more = false,
    this.busy = false,
    this.problem,
    this.page = 1,
  });
  final List<Game> games;
  final Query query;
  final bool more, busy;
  final Problem? problem;
  final int page;
  CatalogState copy({
    List<Game>? games,
    bool? more,
    bool busy = false,
    Problem? problem,
    int? page,
  }) => CatalogState(
    games: games ?? this.games,
    query: query,
    more: more ?? this.more,
    busy: busy,
    problem: problem,
    page: page ?? this.page,
  );
}

sealed class CatalogEvent {}

final class Browse extends CatalogEvent {
  Browse([this.query = const Query()]);
  final Query query;
}

final class LoadMore extends CatalogEvent {}

final class UpdateCard extends CatalogEvent {
  UpdateCard(this.game) : shared = false;
  UpdateCard._shared(this.game) : shared = true;
  final Game game;
  final bool shared;
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc(Catalog catalog) : this._(catalog, null);

  // Feed, search and favorites share edits but keep independent filters and pagination.
  CatalogBloc.linked(CatalogBloc other) : this._(other.catalog, other._edits);

  CatalogBloc._(this.catalog, StreamController<Game>? edits)
    : _edits = edits ?? StreamController<Game>.broadcast(),
      _ownsEdits = edits == null,
      super(const CatalogState(busy: true)) {
    _subscription = _edits.stream.listen(
      (game) => add(UpdateCard._shared(game)),
    );
    on<Browse>(
      (event, emit) => _load(event.query, emit),
      transformer: restartable(),
    );
    on<LoadMore>((_, emit) async {
      if (!state.more || state.busy) return;
      await _load(state.query, emit, append: true);
    }, transformer: droppable());
    on<UpdateCard>((event, emit) {
      if (!event.shared && !_edits.isClosed) _edits.add(event.game);
      if (!state.games.any(
        (g) => g.id == event.game.id && !identical(g, event.game),
      )) {
        return;
      }
      final hide = state.query.shelf == Shelf.favorites && !event.game.favorite;
      emit(
        state.copy(
          busy: state.busy,
          games: [
            for (final game in state.games)
              if (game.id != event.game.id) game else if (!hide) event.game,
          ],
        ),
      );
    });
  }
  final Catalog catalog;
  final StreamController<Game> _edits;
  final bool _ownsEdits;
  late final StreamSubscription<Game> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    if (_ownsEdits) await _edits.close();
    return super.close();
  }

  int _generation = 0;
  Future<void> _load(
    Query query,
    Emitter<CatalogState> emit, {
    bool append = false,
  }) async {
    final generation = ++_generation;
    final page = append ? state.page + 1 : 1;
    // The main list is the reel: a new order every time, unseen games first.
    final reel = _ownsEdits && query.shelf == Shelf.feed;
    final useExclusions =
        append &&
        query.shelf == Shelf.feed &&
        (reel || state.games.length <= 100);
    emit(
      append ? state.copy(busy: true) : CatalogState(query: query, busy: true),
    );
    try {
      final result = await catalog.list(
        query.shelf,
        category: query.category,
        search: query.search,
        page: useExclusions ? 1 : page,
        // The server accepts 100. Older ones were on screen, so it knows them.
        exclude: useExclusions
            ? state.games.reversed.take(100).map((g) => g.id).toList()
            : const [],
        reel: reel,
      );
      if (emit.isDone || generation != _generation) return;
      final seen = state.games.map((game) => game.id).toSet();
      final fresh = result.items.where((game) => seen.add(game.id)).toList();
      final games = [...state.games, ...fresh];
      emit(
        state.copy(
          games: games,
          more: result.more && (reel ? fresh : result.items).isNotEmpty,
          page: page,
        ),
      );
    } catch (e) {
      if (!emit.isDone && generation == _generation) {
        emit(state.copy(problem: problemOf(e)));
      }
    }
  }
}

class CardCubit extends LoadCubit<Game> {
  CardCubit(this.catalog);
  final Catalog catalog;
  Future<Game?> favorite(Game game) => run(() async {
    await catalog.save(game.id, favorite: !game.favorite);
    return game.mark(favorite: !game.favorite);
  });
  Future<Game?> rate(Game game, int value) => run(() async {
    await catalog.save(game.id, rating: value);
    return (await catalog.details(game.id)).game;
  });
}
