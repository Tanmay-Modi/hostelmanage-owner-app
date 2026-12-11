import '../../data/models/room_transfer_request.dart';
import '../network/api_client.dart';

class RoomTransferRepository {
  RoomTransferRepository(this._client);

  final ApiClient _client;

  Future<List<RoomTransferRequest>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/room-transfer-requests/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => RoomTransferRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> approve(String id, String bedId) async {
    await _client.post('/pg/room-transfer-requests/$id/approve', data: {'bed_id': bedId});
  }

  Future<void> reject(String id) async {
    await _client.post('/pg/room-transfer-requests/$id/reject');
  }
}
