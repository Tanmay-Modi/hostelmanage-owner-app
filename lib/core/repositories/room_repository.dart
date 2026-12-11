import '../../data/models/room.dart';
import '../network/api_client.dart';

class RoomRepository {
  RoomRepository(this._client);

  final ApiClient _client;

  Future<List<Room>> list() async {
    final body = await _client.get('/pg/rooms');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Room.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Room> get(String id) async {
    final body = await _client.get('/pg/rooms/$id');
    return Room.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String propertyId,
    required String roomNumber,
    required String type,
    required double monthlyRent,
    required double securityDeposit,
    int? floor,
    List<String>? amenities,
    String? description,
    bool isAc = false,
  }) async {
    await _client.post('/pg/rooms', data: {
      'propertyId': propertyId,
      'roomNumber': roomNumber,
      'type': type,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'floor': floor,
      'amenities': amenities,
      'description': description,
      'isAc': isAc,
    });
  }

  Future<void> update({
    required String id,
    required String propertyId,
    required String roomNumber,
    required String type,
    required double monthlyRent,
    required double securityDeposit,
    int? floor,
    List<String>? amenities,
    String? description,
    bool isAc = false,
  }) async {
    await _client.put('/pg/rooms/$id', data: {
      'propertyId': propertyId,
      'roomNumber': roomNumber,
      'type': type,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'floor': floor,
      'amenities': amenities,
      'description': description,
      'isAc': isAc,
    });
  }

  Future<void> setMaintenance(String id) async {
    await _client.post('/pg/rooms/$id/maintenance');
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/rooms/$id');
  }
}
