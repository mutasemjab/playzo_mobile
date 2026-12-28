import 'models.dart';

abstract interface class Accounts {
  Stream<void> get expired;
  Future<Player?> restore();
  Future<Player> signIn(
    String phone,
    String password, {
    required String region,
  });
  Future<MailChallenge> sendCode(String email, VerificationPurpose purpose);
  Future<MailProof> verify(
    String email,
    VerificationPurpose purpose,
    String code,
  );
  Future<Player> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String region,
    required String ticket,
  });
  Future<void> resetPassword({
    required String email,
    required String password,
    required String ticket,
    String? phone,
    String? region,
  });
  Future<Player> update({
    String? name,
    String? country,
    Set<int>? categories,
    String? title,
  });
  Future<void> signOut();
}

abstract interface class Catalog {
  Future<List<Category>> categories();
  Future<Batch<Game>> list(
    Shelf shelf, {
    int page = 1,
    int? category,
    String? search,
    List<int> exclude = const [],
  });
  Future<GamePage> details(int id);
  Future<void> save(int id, {bool? favorite, int? rating, Object? progress});
  Future<ShareCard> share(int id, {String? sessionId});
  Future<Invitation> invite(String code);
}

abstract interface class Arena {
  Future<Batch<Challenge>> competitions(int page);
  Future<Batch<Entry>> ranking(
    int gameId, {
    int? challengeId,
    String? country,
    String? code,
    int page = 1,
  });
  Future<Round> start(int gameId, {int? challengeId, String? code});
  Future<void> pulse(String sessionId, {bool leave = false});
  Future<Result> finish(String sessionId, {int? score, String? signature});
}

abstract interface class Studio {
  Future<Batch<Submission>> games(int page);
  Future<void> submit(Submission game);
  Future<Analytics> analytics(int id);
  Future<String> key(int id);
}
