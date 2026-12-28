import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/domain/repositories.dart';

const category = Category(1, 'Arcade', 'أركيد');

Game game(int id) => Game(
  id: id,
  name: 'Orbit $id',
  description: 'Find the little stars',
  url: Uri.parse('https://games.example.org/play/$id'),
  category: category,
  max: 2000,
);

const player = Player(
  id: 3,
  name: 'Luna',
  email: 'luna@example.org',
  country: 'JO',
  title: null,
  xp: 100,
  level: 2,
  coins: 5,
  streak: 1,
  nextLevel: 200,
  interests: {},
  titles: {},
);

class TestAccounts extends Mock implements Accounts {
  @override
  Stream<void> get expired => const Stream.empty();
  @override
  Future<Player?> restore() async => null;
}

class TestCatalog extends Mock implements Catalog {
  final queries = <({Shelf shelf, String? search, int page, List<int> ids})>[];
  Future<Batch<Game>> Function(int index)? response;
  @override
  Future<List<Category>> categories() async => [category];
  @override
  Future<Batch<Game>> list(
    Shelf shelf, {
    int page = 1,
    int? category,
    String? search,
    List<int> exclude = const [],
  }) async {
    queries.add((shelf: shelf, search: search, page: page, ids: exclude));
    return response?.call(queries.length) ??
        Batch([game(1), game(2), game(3)], false);
  }
}

class TestArena extends Mock implements Arena {}
