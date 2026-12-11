import '../../data/models/move_out_request.dart';
import '../network/api_client.dart';

class MoveOutRepository {
  MoveOutRepository(this._client);

  final ApiClient _client;

  Future<List<MoveOutRequest>> listPending() async {
    final body = await _client.get('/pg/move-outs');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => MoveOutRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> approve(String id) async {
    await _client.post('/pg/move-outs/$id/approve');
  }

  Future<void> reject(String id, String reason) async {
    await _client.post('/pg/move-outs/$id/reject', data: {'reason': reason});
  }
}
