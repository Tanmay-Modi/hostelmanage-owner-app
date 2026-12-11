import '../../data/models/notice.dart';
import '../network/api_client.dart';

class NoticeRepository {
  NoticeRepository(this._client);

  final ApiClient _client;

  Future<List<Notice>> list() async {
    final body = await _client.get('/pg/notices');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Notice.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String propertyId,
    required String title,
    required String content,
    required String type,
    required String priority,
    String audience = 'All Tenants',
  }) async {
    await _client.post('/pg/notices', data: {
      'propertyId': propertyId,
      'title': title,
      'content': content,
      'type': type,
      'priority': priority,
      'audience': audience,
    });
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/notices/$id');
  }
}
