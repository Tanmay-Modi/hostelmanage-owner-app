import '../network/api_client.dart';

class BroadcastRepository {
  BroadcastRepository(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> send({required String propertyId, required String message}) async {
    final body = await _client.post('/pg/broadcast', data: {'property_id': propertyId, 'message': message});
    return body['data'] as Map<String, dynamic>? ?? {};
  }

  Future<List<Map<String, dynamic>>> history(String propertyId, {int page = 1, int perPage = 25}) async {
    final body = await _client.get('/pg/broadcast/history', queryParameters: {
      'property_id': propertyId,
      'page': page,
      'per_page': perPage,
    });
    final data = (body['data'] as List?) ?? const [];
    return data.cast<Map<String, dynamic>>();
  }
}
