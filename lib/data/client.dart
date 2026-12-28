import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/environment.dart';
import '../domain/models.dart';

typedef Json = Map<String, dynamic>;

abstract interface class TokenVault {
  Future<String?> read();
  Future<void> write(String? token);
}

class EncryptedVault implements TokenVault {
  static const _storage = FlutterSecureStorage();
  EncryptedVault(String origin)
    : _key = 'playzo.v2.${Uri.encodeComponent(origin)}.session';
  final String _key;
  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String? token) => token == null
      ? _storage.delete(key: _key)
      : _storage.write(key: _key, value: token);
}

class Client {
  Client(this.env, this.vault, this.language, {Dio? http})
    : _http =
          http ??
          Dio(
            BaseOptions(
              baseUrl: '${env.api}/',
              followRedirects: false,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 16),
              headers: {'Accept': 'application/json'},
              listFormat: ListFormat.multi,
            ),
          );
  final Environment env;
  final TokenVault vault;
  final String Function() language;
  final Dio _http;
  final expired = StreamController<void>.broadcast();
  String? _token;

  Future<bool> restore() async {
    try {
      _token = await vault.read();
      return _token != null;
    } catch (_) {
      throw Problem.storage;
    }
  }

  Future<void> session(String? value) async {
    if (value == null) _token = null;
    try {
      await vault.write(value);
      _token = value;
    } catch (_) {
      throw Problem.storage;
    }
  }

  Future<Json> request(
    String path, {
    String method = 'GET',
    Object? body,
    Json? query,
    bool anonymous = false,
  }) async {
    final token = anonymous ? null : _token;
    try {
      final response = await _http.request<Object?>(
        path,
        queryParameters: query,
        data: body,
        options: Options(
          method: method,
          headers: {
            'lang': language(),
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );
      if (response.statusCode == 204) return {};
      if (response.data is! Json) throw Problem.server;
      return response.data! as Json;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 && token != null && token == _token) {
        try {
          await session(null);
        } finally {
          expired.add(null);
        }
      }
      final data = error.response?.data;
      final errors = data is Json ? data['errors'] : null;
      if (status == 422 && errors is Map) {
        if (errors.containsKey('ticket')) throw Problem.verificationExpired;
        if (errors.containsKey('code')) throw Problem.invalidCode;
        if (errors.containsKey('phone')) throw Problem.badPhone;
      }
      if (status == 409 && (path == 'register' || path == 'password/reset')) {
        throw Problem.registrationConflict;
      }
      if (status == 503 && path == 'auth/code') throw Problem.mailUnavailable;
      throw switch (status) {
        401 => Problem.expired,
        403 => Problem.forbidden,
        404 => Problem.missing,
        409 => Problem.conflict,
        422 when path == 'login' => Problem.credentials,
        422 when path.endsWith('/finish') => Problem.timeout,
        422 || 413 => Problem.invalid,
        429 => Problem.limit,
        null => Problem.offline,
        _ => Problem.server,
      };
    }
  }

  void dispose() {
    _http.close(force: true);
    expired.close();
  }
}
