import '../../data/models/hostel_rule.dart';
import '../network/api_client.dart';

class HostelRuleRepository {
  HostelRuleRepository(this._client);

  final ApiClient _client;

  Future<List<HostelRule>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/hostel-rules/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => HostelRule.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create(String propertyId, String title, String? description) async {
    await _client.post('/pg/hostel-rules', data: {
      'propertyId': propertyId,
      'title': title,
      'description': description,
    });
  }

  Future<void> update(String id, String title, String? description) async {
    await _client.put('/pg/hostel-rules/$id', data: {'title': title, 'description': description});
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/hostel-rules/$id');
  }

  Future<void> toggle(String id) async {
    await _client.post('/pg/hostel-rules/$id/toggle');
  }

  Future<void> moveUp(String id) async {
    await _client.post('/pg/hostel-rules/$id/move-up');
  }

  Future<void> moveDown(String id) async {
    await _client.post('/pg/hostel-rules/$id/move-down');
  }
}
