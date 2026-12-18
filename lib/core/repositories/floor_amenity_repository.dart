import '../../data/models/floor_amenity.dart';
import '../network/api_client.dart';

/// Talks to `/api/pg/floor-amenities` — a shared global catalog, not scoped to
/// one property. Owners can list the active ones and add a new one, but can't
/// edit/delete an existing entry (that stays web-only, Super-Admin-gated,
/// since it affects every other property using it too).
class FloorAmenityRepository {
  FloorAmenityRepository(this._client);

  final ApiClient _client;

  Future<List<FloorAmenity>> list() async {
    final body = await _client.get('/pg/floor-amenities');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => FloorAmenity.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FloorAmenity> create(String name, {String icon = '🏢'}) async {
    final body = await _client.post('/pg/floor-amenities', data: {'name': name, 'icon': icon});
    return FloorAmenity.fromJson(body['data'] as Map<String, dynamic>);
  }
}
