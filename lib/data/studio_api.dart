import 'package:dio/dio.dart';

import '../domain/models.dart';
import '../domain/repositories.dart';
import 'client.dart';
import 'mappers.dart';

class StudioApi implements Studio {
  StudioApi(this.api);
  final Client api;
  static const path = 'developer/games';
  @override
  Future<Batch<Submission>> games(int page) async =>
      batch(await api.request(path, query: {'page': page}), submissionFrom);
  @override
  Future<void> submit(Submission game) async {
    final image = game.image;
    final form = FormData.fromMap({
      if (game.id != null) '_method': 'PUT',
      'name': game.name,
      'url': game.url,
      'description': game.description,
      'category_id': game.categoryId,
      'preview_url': game.preview ?? '',
      'target_score': game.target,
      'max_score': game.max,
      'signed_scores': game.signed ? '1' : '0',
      if (image != null)
        'image': MultipartFile.fromBytes(image.bytes, filename: image.name),
    });
    await api.request(
      game.id == null ? path : '$path/${game.id}',
      method: 'POST',
      body: form,
    );
  }

  @override
  Future<Analytics> analytics(int id) async {
    final r = (await api.request('$path/$id/analytics'))['data'] as Json;
    return (
      players: number(r['players']),
      plays: number(r['plays']),
      seconds: number(r['seconds']),
      days: number(r['qualified_player_days']),
      micros: number(r['estimated_usd_micros']),
      rate: number(r['rate_usd_micros']),
    );
  }

  @override
  Future<String> key(int id) async =>
      (await api.request('$path/$id/key'))['signing_key'] as String;
}
