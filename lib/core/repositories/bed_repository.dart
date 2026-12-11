import '../../data/models/bed.dart';
import '../network/api_client.dart';

class BedRepository {
  BedRepository(this._client);

  final ApiClient _client;

  Future<List<Bed>> listAvailableByProperty(String propertyId) async {
    final body = await _client.get('/pg/beds/property/$propertyId/available');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Bed.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Bed>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/beds/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Bed.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Bed> get(String id) async {
    final body = await _client.get('/pg/beds/$id');
    return Bed.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> assign(String id, String tenantId) async {
    await _client.post('/pg/beds/$id/assign', data: {'tenant_id': tenantId});
  }

  Future<void> vacate(String id) async {
    await _client.post('/pg/beds/$id/vacate');
  }

  Future<void> transfer(String id, String newBedId) async {
    await _client.post('/pg/beds/$id/transfer', data: {'new_bed_id': newBedId});
  }
}
