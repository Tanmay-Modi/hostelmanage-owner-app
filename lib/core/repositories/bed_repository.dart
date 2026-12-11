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
}
