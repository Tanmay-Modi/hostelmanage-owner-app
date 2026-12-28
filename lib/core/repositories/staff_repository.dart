import '../../data/models/staff.dart';
import '../network/api_client.dart';

class StaffRepository {
  StaffRepository(this._client);

  final ApiClient _client;

  Future<List<Staff>> list() async {
    final body = await _client.get('/pg/staff');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Staff.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _client.post('/pg/staff', data: data);
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await _client.put('/pg/staff/$id', data: data);
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/staff/$id');
  }
}
