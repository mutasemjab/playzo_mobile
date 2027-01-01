import '../domain/models.dart';
import '../domain/repositories.dart';
import 'client.dart';
import 'mappers.dart';

class LiveApi implements Live {
  LiveApi(this.api);
  final Client api;

  @override
  Future<LiveRoom> players() async {
    final r = await api.request('live');
    return (
      players: decodeList(
        r['data'],
        (row) => LivePlayer(
          number(row['id']),
          row['name'],
          row['title'],
          row['original'],
        ),
      ),
      connection: serversFrom(r['connection']),
    );
  }

  @override
  Future<String> ask(int player, String offer) async {
    final r = await api.request(
      'live/$player',
      method: 'POST',
      body: {'offer': offer},
    );
    return r['data']['id'] as String;
  }

  @override
  Future<({String status, String? answer})> watch(String id) async {
    final data = (await api.request('watches/$id'))['data'] as Json;
    return (
      status: data['status'] as String,
      answer: data['answer'] as String?,
    );
  }

  @override
  Future<void> decide(
    String id,
    String status, {
    String? answer,
    bool report = false,
  }) async {
    await api.request(
      'watches/$id',
      method: 'PUT',
      body: {'status': status, 'answer': ?answer, if (report) 'report': true},
    );
  }
}
