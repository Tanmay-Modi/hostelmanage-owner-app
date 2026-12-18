import '../../data/models/floor.dart';
import '../network/api_client.dart';

/// Talks to `/api/pg/floors` — the mobile counterpart of the web's
/// Admin\Controller\HostelOwner\FloorController.
class FloorRepository {
  FloorRepository(this._client);

  final ApiClient _client;

  Future<List<Floor>> list() async {
    final body = await _client.get('/pg/floors');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Floor.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Floor> create({
    required int floorNumber,
    required String label,
    String? description,
    List<String> amenityIds = const [],
    int? totalRooms,
  }) async {
    final body = await _client.post('/pg/floors', data: {
      'floorNumber': floorNumber,
      'label': label,
      'description': description,
      'amenityIds': amenityIds,
      'totalRooms': totalRooms,
    });
    return Floor.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Floor> update(
    String id, {
    required int floorNumber,
    required String label,
    String? description,
    List<String> amenityIds = const [],
    int? totalRooms,
  }) async {
    final body = await _client.put('/pg/floors/$id', data: {
      'floorNumber': floorNumber,
      'label': label,
      'description': description,
      'amenityIds': amenityIds,
      'totalRooms': totalRooms,
    });
    return Floor.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/floors/$id');
  }
}
