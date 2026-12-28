import 'package:flutter/foundation.dart';

class Environment {
  Environment(this.api, {required this.local});
  final Uri api;
  final bool local;

  static Environment? load() {
    const configured = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://playzo.mutasemjaber.online/api/v1',
    );
    const webPreview = bool.fromEnvironment('LOCAL_PREVIEW');
    final allowLocal =
        !kReleaseMode ||
        (kIsWeb &&
            webPreview &&
            const ['127.0.0.1', 'localhost'].contains(Uri.base.host));
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    final value = configured.isNotEmpty
        ? configured
        : allowLocal
        ? 'http://$host:8000/api/v1'
        : '';
    final parsed = Uri.tryParse(value.replaceFirst(RegExp(r'/+$'), ''));
    if (parsed == null ||
        !parsed.hasAuthority ||
        parsed.host.isEmpty ||
        parsed.userInfo.isNotEmpty ||
        parsed.hasQuery ||
        parsed.hasFragment ||
        !parsed.path.endsWith('/api/v1')) {
      return null;
    }
    if (parsed.scheme != 'https' && !(allowLocal && parsed.scheme == 'http')) {
      return null;
    }
    if (!allowLocal &&
        ['localhost', '127.0.0.1', '10.0.2.2', '::1'].contains(parsed.host)) {
      return null;
    }
    return Environment(parsed, local: allowLocal);
  }

  bool permits(Uri url) =>
      url.hasAuthority &&
      url.userInfo.isEmpty &&
      (url.scheme == 'https' ||
          (local && url.scheme == 'http' && url.origin == api.origin));

  String? inviteCode(Uri uri) {
    if (!permits(uri) || uri.origin != api.origin) return null;
    final path = api.path.substring(0, api.path.length - '/api/v1'.length);
    final match = RegExp(
      '^${RegExp.escape(path)}'
      r'/s/([A-Za-z0-9]{32})/?$',
    ).firstMatch(uri.path);
    return match?.group(1);
  }
}
