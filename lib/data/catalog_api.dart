import '../domain/models.dart';
import '../domain/repositories.dart';
import 'client.dart';
import 'mappers.dart';
import 'packaged_catalog.dart';

class CatalogApi implements Catalog {
  CatalogApi(this.api);
  final Client api;
  @override
  Future<List<Category>> categories() async =>
      decodeList((await api.request('categories'))['data'], categoryFrom);
  @override
  Future<Batch<Game>> list(
    Shelf shelf, {
    int page = 1,
    int? category,
    String? search,
    List<int> exclude = const [],
  }) async {
    final packaged = PackagedCatalog(api.env.api);
    Future<Batch<Game>> preview({bool offline = false}) => packaged.list(
      originalsOnly: offline || shelf == Shelf.originals,
      page: page,
      category: category,
      search: search,
      exclude: exclude,
    );
    if (exclude.any((id) => id < 0)) return preview();
    try {
      final result = await api.request(
        shelf.name,
        query: {
          'page': page,
          'per_page': 16,
          'category_id': ?category,
          if (search != null && search.isNotEmpty) 'search': search,
          if (exclude.isNotEmpty) 'exclude[]': exclude,
        },
      );
      final found = batch(result, gameFrom);
      // Respect empty/archived catalogs after the server upgrade.
      if (result['catalog_version'] == null &&
          found.items.isEmpty &&
          (shelf == Shelf.feed || shelf == Shelf.originals) &&
          exclude.isEmpty &&
          page == 1) {
        return await preview();
      }
      return found;
    } on Problem catch (error) {
      if (shelf == Shelf.originals && error == Problem.missing) {
        return preview();
      }
      if ((shelf == Shelf.feed || shelf == Shelf.originals) &&
          page == 1 &&
          exclude.isEmpty &&
          (error == Problem.timeout || error == Problem.offline)) {
        return preview(offline: true);
      }
      rethrow;
    }
  }

  @override
  Future<GamePage> details(int id) async {
    if (id < 0) return PackagedCatalog(api.env.api).details(id);
    final r = await api.request('games/$id');
    return GamePage(
      gameFrom(r['data']),
      decodeList(r['similar'], gameFrom),
      decodeList(r['data']['challenges'], challengeFrom),
    );
  }

  @override
  Future<void> save(
    int id, {
    bool? favorite,
    int? rating,
    Object? progress,
  }) async {
    await api.request(
      'games/$id/state',
      method: 'PUT',
      body: {
        'favorite': ?favorite,
        if (rating != null) 'rating': rating == 0 ? null : rating,
        'progress': ?progress,
      },
    );
  }

  @override
  Future<ShareCard> share(int id, {String? sessionId}) async {
    final r = await api.request(
      'games/$id/shares',
      method: 'POST',
      body: {'challenge': sessionId != null, 'session_id': ?sessionId},
    );
    final data = r['data'] as Json;
    final url = Uri.parse(data['url']);
    if (api.env.inviteCode(url) == null) throw Problem.invalid;
    return (url: url, message: data['message'] as String);
  }

  @override
  Future<Invitation> invite(String code) async {
    if (!RegExp(r'^[A-Za-z0-9]{32}$').hasMatch(code)) throw Problem.invalid;
    final r = await api.request('shares/$code');
    final data = r['data'] as Json;
    return Invitation(
      gameFrom(r['game']),
      code,
      data['active'] == true ? challengeFrom(data['challenge']) : null,
      data['challenge'] != null && data['active'] != true,
    );
  }
}
