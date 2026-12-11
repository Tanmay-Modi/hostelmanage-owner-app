import '../../data/models/property.dart';
import '../network/api_client.dart';

class PropertyRepository {
  PropertyRepository(this._client);

  final ApiClient _client;

  /// Also doubles as the session-bootstrap validation call (there is no
  /// dedicated `/api/pg/me` endpoint) — a 401 here means the stored token
  /// is no longer valid.
  Future<List<Property>> listMyProperties() async {
    final body = await _client.get('/pg/properties');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Property.fromJson(e as Map<String, dynamic>)).toList();
  }
}
