import 'dart:typed_data';

import 'game_names.dart';

enum Shelf { feed, originals, trending, everyone, recent, favorites }

enum Problem {
  offline,
  server,
  invalid,
  credentials,
  badPhone,
  invalidCode,
  verificationExpired,
  registrationConflict,
  mailUnavailable,
  expired,
  forbidden,
  missing,
  limit,
  timeout,
  conflict,
  unsupported,
  storage,
}

class Category {
  const Category(this.id, this.name, this.arabic);
  final int id;
  final String name, arabic;
  String label(String lang) =>
      lang == 'ar' ? arabic : GameNames.categories[lang]?[name] ?? name;
}

class Game {
  const Game({
    required this.id,
    required this.name,
    required this.description,
    required this.url,
    required this.category,
    this.cover,
    this.preview,
    this.plays = 0,
    this.high,
    this.best,
    this.rating,
    this.mine,
    this.favorite = false,
    this.liked = false,
    this.likes = 0,
    this.provider,
    this.target = 100,
    this.max = 1000000,
    this.signed = false,
    this.audience = 0,
    this.original,
  });
  final String? original, provider;
  bool get mentogames =>
      url.host == 'mentogames.com' && url.path.startsWith('/embed/');
  bool get external => provider != null || mentogames;
  bool get localPreview => id < 0;
  final int id, plays, likes, target, max, audience;
  final int? high, best, mine;
  final bool favorite, liked, signed;
  final double? rating;
  final String name, description;
  final Uri url;
  final Uri? cover, preview;
  final Category category;
  Game mark({bool? favorite, bool? liked}) => Game(
    id: id,
    name: name,
    description: description,
    url: url,
    category: category,
    cover: cover,
    preview: preview,
    plays: plays,
    high: high,
    best: best,
    rating: rating,
    mine: mine,
    favorite: favorite ?? this.favorite,
    liked: liked ?? this.liked,
    likes:
        likes +
        (liked == null || liked == this.liked
            ? 0
            : liked
            ? 1
            : -1),
    provider: provider,
    target: target,
    max: max,
    signed: signed,
    audience: audience,
    original: original,
  );
}

enum VerificationPurpose { register, reset }

typedef MailChallenge = ({int digits, int retryAfter});
typedef MailProof = ({String ticket, bool needsPhone});

class Player {
  const Player({
    required this.id,
    required this.name,
    required this.email,
    required this.country,
    required this.title,
    required this.xp,
    required this.level,
    required this.coins,
    required this.streak,
    required this.nextLevel,
    required this.interests,
    required this.titles,
    this.dailyOriginals,
    this.phone,
  });
  final int? dailyOriginals;
  final int id, xp, level, coins, streak, nextLevel;
  final String name, email;
  final String? country, title, phone;
  final Set<int> interests;
  final Set<String> titles;
}

class Challenge {
  const Challenge({
    required this.id,
    required this.gameId,
    required this.type,
    required this.label,
    required this.target,
    required this.endsAt,
    this.gameName,
    this.seconds,
  });
  final int id, gameId, target;
  final String type, label;
  final String? gameName;
  final int? seconds;
  final DateTime endsAt;
}

class Entry {
  const Entry(this.rank, this.name, this.title, this.score);
  final int rank, score;
  final String name;
  final String? title;
}

class GamePage {
  const GamePage(this.game, this.similar, this.challenges);
  final Game game;
  final List<Game> similar;
  final List<Challenge> challenges;
}

class Batch<T> {
  const Batch(this.items, this.more);
  final List<T> items;
  final bool more;
}

class Invitation {
  const Invitation(this.game, this.code, this.challenge, this.expired);
  final Game game;
  final String code;
  final Challenge? challenge;
  final bool expired;
}

class Round {
  const Round({this.id, this.progress, this.expires, this.offline = false});
  final bool offline;
  final String? id;
  final Object? progress;
  final DateTime? expires;
}

class Result {
  const Result({
    required this.score,
    this.best,
    this.sessionId,
    this.won,
    this.profile,
    this.verified = false,
    this.xp = 0,
    this.coins = 0,
    this.offline = false,
  });
  final bool offline;
  final int score, xp, coins;
  final int? best;
  final Player? profile;
  final String? sessionId;
  final bool? won;
  final bool verified;
}

typedef ShareCard = ({Uri url, String message});
typedef ImageUpload = ({Uint8List bytes, String name});

class Submission {
  const Submission({
    this.id,
    required this.name,
    required this.description,
    required this.url,
    required this.categoryId,
    required this.target,
    required this.max,
    required this.signed,
    this.image,
    this.preview,
    this.status = 'pending',
    this.note,
  });
  final int? id;
  final int categoryId, target, max;
  final String name, description, url, status;
  final String? note, preview;
  final ImageUpload? image;
  final bool signed;
}

typedef Analytics = ({
  int players,
  int plays,
  int seconds,
  int days,
  int micros,
  int rate,
});

typedef PeerServers = ({List<Map<String, dynamic>> servers, bool relay});

class WatchRequest {
  const WatchRequest(this.id, this.name, this.offer, this.connection);
  final String id, name, offer;
  final PeerServers connection;
}

class LivePlayer {
  const LivePlayer(this.id, this.name, this.title, this.original);
  final int id;
  final String name;
  final String? title, original;
}

typedef LiveRoom = ({List<LivePlayer> players, PeerServers connection});
