import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';
import '../domain/repositories.dart';
import 'client.dart';
import 'mappers.dart';
import 'packaged_catalog.dart';

class CatalogApi implements Catalog {
  CatalogApi(this.api, [this.prefs])
    : _seen = [
        for (final id in prefs?.getString(_key)?.split(',') ?? const <String>[])
          ?int.tryParse(id),
      ];
  final Client api;
  final SharedPreferences? prefs;
  static const _key = 'seen_games';

  /// Oldest first.
  final List<int> _seen;
  bool _offline = false;

  /// Staff are adding games, so the server puts the newest first, seen or not.
  bool _entryMode = false;

  @override
  void seen(int id) {
    _seen
      ..remove(id)
      ..add(id);
    // shortcut: a guest's device remembers 10,000 games, move to a database if
    // guests ever pass that. Signed-in players are also remembered by the server.
    if (_seen.length > 10000) _seen.removeAt(0);
    _remember();
  }

  void _remember() => prefs?.setString(_key, _seen.join(','));

  /// One bit per server id. Ids from the packaged preview are negative.
  String _bits() {
    // The server accepts 24,000 characters, which cover ids below 144,000.
    final ids = _seen.where((id) => id > 0 && id < 144000);
    final bytes = Uint8List(ids.fold(0, (a, b) => a > b ? a : b) ~/ 8 + 1);
    for (final id in ids) {
      bytes[id ~/ 8] |= 1 << id % 8;
    }
    return base64Encode(bytes);
  }

  /// Unseen games only. When none are left, the older half counts as unseen
  /// again, which keeps the latest games away the longest.
  Future<Batch<Game>> _reel(List<int> exclude) async {
    final page = await _list(Shelf.feed, exclude: exclude, reel: true);
    final fresh = page.items.where((g) => !_seen.contains(g.id)).toList();
    if (_entryMode || page.items.isEmpty) return page;
    if (fresh.isNotEmpty) {
      return Batch(fresh, page.more || fresh.length < page.items.length);
    }
    _seen.removeRange(0, (_seen.length + 1) ~/ 2);
    _remember();
    return _list(Shelf.feed, exclude: exclude, reel: true);
  }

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
    bool reel = false,
  }) async {
    if (reel) return _reel(exclude);
    return _list(
      shelf,
      page: page,
      category: category,
      search: search,
      exclude: exclude,
    );
  }

  Future<Batch<Game>> _list(
    Shelf shelf, {
    int page = 1,
    int? category,
    String? search,
    List<int> exclude = const [],
    bool reel = false,
  }) async {
    final packaged = PackagedCatalog(api.env.api);
    Future<Batch<Game>> preview() => packaged.list(
      originalsOnly: _offline || shelf == Shelf.originals,
      page: page,
      category: category,
      search: search,
      exclude: exclude,
      seen: reel ? _seen.toSet() : null,
    );
    if (exclude.any((id) => id < 0)) return preview();
    try {
      final result = reel
          ? await api.request(
              shelf.name,
              method: 'POST',
              body: {'per_page': 16, 'exclude': exclude, 'seen': _bits()},
            )
          : await api.request(
              shelf.name,
              query: {
                'page': page,
                'per_page': 16,
                'category_id': ?category,
                if (search != null && search.isNotEmpty) 'search': search,
                if (exclude.isNotEmpty) 'exclude[]': exclude,
              },
            );
      _offline = false;
      _entryMode = result['entry_mode'] == true;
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
        // Embedded games need a connection, so later pages stay with Originals.
        _offline = true;
        _entryMode = false;
        return preview();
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
    bool? liked,
    int? rating,
    Object? progress,
  }) async {
    await api.request(
      'games/$id/state',
      method: 'PUT',
      body: {
        'favorite': ?favorite,
        'liked': ?liked,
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
