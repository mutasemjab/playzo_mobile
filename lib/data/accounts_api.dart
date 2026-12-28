import '../domain/models.dart';
import '../domain/repositories.dart';
import 'client.dart';
import 'mappers.dart';

class AccountsApi implements Accounts {
  AccountsApi(this.api);
  final Client api;
  @override
  Stream<void> get expired => api.expired.stream;
  @override
  Future<Player?> restore() async {
    if (!await api.restore()) return null;
    return playerFrom((await api.request('me'))['data']);
  }

  Future<Json> _submit(String path, Json fields) =>
      api.request(path, method: 'POST', anonymous: true, body: fields);

  Future<Player> _authorize(String path, Json fields) async {
    final r = await _submit(path, fields);
    final player = playerFrom(r['data']);
    await api.session(r['token'] as String);
    return player;
  }

  @override
  Future<Player> signIn(
    String phone,
    String password, {
    required String region,
  }) => _authorize('login', {
    'phone': phone,
    'phone_region': region,
    'password': password,
  });

  @override
  Future<MailChallenge> sendCode(
    String email,
    VerificationPurpose purpose,
  ) async {
    final r = await _submit('auth/code', {
      'email': email,
      'purpose': purpose.name,
    });
    return (digits: number(r['digits']), retryAfter: number(r['retry_after']));
  }

  @override
  Future<MailProof> verify(
    String email,
    VerificationPurpose purpose,
    String code,
  ) async {
    final r = await _submit('auth/verify', {
      'email': email,
      'purpose': purpose.name,
      'code': code,
    });
    return (
      ticket: r['ticket'] as String,
      needsPhone: r['needs_phone'] == true,
    );
  }

  @override
  Future<Player> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String region,
    required String ticket,
  }) => _authorize('register', {
    'name': name,
    'email': email,
    'phone': phone,
    'phone_region': region,
    'password': password,
    'ticket': ticket,
  });

  @override
  Future<void> resetPassword({
    required String email,
    required String password,
    required String ticket,
    String? phone,
    String? region,
  }) async {
    await _submit('password/reset', {
      'email': email,
      'password': password,
      'ticket': ticket,
      'phone': ?phone,
      'phone_region': ?region,
    });
    await api.session(null);
  }

  @override
  Future<Player> update({
    String? name,
    String? country,
    Set<int>? categories,
    String? title,
  }) async {
    final r = await api.request(
      'me',
      method: 'PATCH',
      body: {
        'name': ?name,
        if (country != null) 'country': country.isEmpty ? null : country,
        if (categories != null) 'preferred_categories': categories.toList(),
        if (title != null) 'title': title.isEmpty ? null : title,
      },
    );
    return playerFrom(r['data']);
  }

  @override
  Future<void> signOut() async {
    try {
      await api.request('logout', method: 'POST');
    } finally {
      await api.session(null);
    }
  }
}
