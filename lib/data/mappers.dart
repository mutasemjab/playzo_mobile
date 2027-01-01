import '../domain/models.dart';
import 'client.dart';

List<T> decodeList<T>(Object? items, T Function(Json) map) =>
    (items as List? ?? const []).cast<Json>().map(map).toList(growable: false);

Batch<T> batch<T>(Json json, T Function(Json) map) => Batch(
  decodeList(json['data'], map),
  json['next_page_url'] != null || json['links']?['next'] != null,
);

int number(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

Category categoryFrom(Json row) =>
    Category(number(row['id']), row['name'], row['name_ar']);

Player playerFrom(Json row) => Player(
  id: number(row['id']),
  name: row['name'],
  email: row['email'],
  phone: row['phone'],
  country: row['country'],
  title: row['title'],
  xp: number(row['xp']),
  level: number(row['level']),
  coins: number(row['coins']),
  streak: number(row['streak']),
  nextLevel: number(row['next_level_xp']),
  dailyOriginals: row['daily_originals'] as int?,
  interests: (row['preferred_categories'] as List).map(number).toSet(),
  titles: decodeList(row['achievements'], (a) => a['title'] as String).toSet(),
);

Game gameFrom(Json row) => Game(
  id: number(row['id']),
  name: row['name'],
  description: row['description'],
  url: Uri.parse(row['url']),
  category: categoryFrom(row['category']),
  cover: row['cover_url'] == null ? null : Uri.tryParse(row['cover_url']),
  preview: row['preview_url'] == null ? null : Uri.tryParse(row['preview_url']),
  plays: number(row['play_count']),
  high: row['high_score'],
  best: row['my_best'],
  favorite: row['is_favorite'] == true,
  liked: row['is_liked'] == true,
  likes: number(row['likes']),
  provider: row['provider'] as String?,
  rating: (row['rating'] as num?)?.toDouble(),
  mine: row['my_rating'],
  target: number(row['target_score']),
  max: number(row['max_score']),
  signed: row['score_mode'] == 'signed',
  audience: number(row['players_24h']),
  original: row['original'] as String?,
);

Challenge challengeFrom(Json row) => Challenge(
  id: number(row['id']),
  gameId: number(row['game_id']),
  type: row['type'],
  label: row['title'],
  target: number(row['target']),
  endsAt: DateTime.parse(row['ends_at']),
  gameName: row['game']?['name'],
  seconds: row['time_limit'],
);

Submission submissionFrom(Json row) => Submission(
  id: number(row['id']),
  name: row['name'],
  description: row['description'],
  url: row['url'],
  categoryId: number(row['category_id']),
  target: number(row['target_score']),
  max: number(row['max_score']),
  signed: row['signed_scores'] == true,
  status: row['status'],
  preview: row['preview_url'],
  note: row['review_note'],
);

PeerServers serversFrom(Json row) => (
  servers: (row['servers'] as List).cast<Json>(),
  relay: row['relay'] == true,
);
