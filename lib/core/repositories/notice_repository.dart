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

  Future<Map<String, dynamic>> create({
    required String propertyId,
    required String title,
    required String content,
    required String type,
    required String priority,
    String audience = 'All Tenants',
    bool notifyWhatsapp = false,
  }) async {
    final body = await _client.post('/pg/notices', data: {
      'propertyId': propertyId,
      'title': title,
      'content': content,
      'type': type,
      'priority': priority,
      'audience': audience,
      if (notifyWhatsapp) 'notify_whatsapp': true,
    });
    return body['data'] as Map<String, dynamic>? ?? {};
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/notices/$id');
  }
}
