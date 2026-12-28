import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/models.dart';

Problem problemOf(Object error) => error is Problem ? error : Problem.server;

class AsyncState<T> {
  const AsyncState({this.value, this.problem, this.busy = false});
  final T? value;
  final Problem? problem;
  final bool busy;
}

// A newer query invalidates every response still in flight for the old one.
class LoadCubit<T> extends Cubit<AsyncState<T>> {
  LoadCubit() : super(const AsyncState());
  int _ticket = 0;
  Future<T?> run(Future<T> Function() request, {bool retain = false}) async {
    if (isClosed) return null;
    final ticket = ++_ticket;
    final previous = retain ? state.value : null;
    emit(AsyncState(value: previous, busy: true));
    try {
      final value = await request();
      if (isClosed || ticket != _ticket) return null;
      emit(AsyncState(value: value));
      return value;
    } catch (error) {
      if (!isClosed && ticket == _ticket) {
        emit(AsyncState(value: previous, problem: problemOf(error)));
      }
      return null;
    }
  }
}

class PagedCubit<T> extends LoadCubit<Batch<T>> {
  PagedCubit(this.request);
  final Future<Batch<T>> Function(int) request;
  int _page = 1;
  Future<void> refresh() async {
    _page = 1;
    await run(() => request(1));
  }

  Future<void> more() async {
    final last = state.value;
    if (state.busy || last == null || !last.more) return;
    final next = await run(() async {
      final result = await request(_page + 1);
      return Batch([...last.items, ...result.items], result.more);
    }, retain: true);
    if (next != null) _page++;
  }
}
