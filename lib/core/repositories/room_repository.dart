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

  /// Every room of one hostel, whatever its status. Unlike [list]
  /// (`/pg/rooms` only returns rooms that still have a free bed), this
  /// includes full and under-maintenance rooms. Older server builds omit
  /// `property_id` here, so it's filled in from [propertyId].
  Future<List<Room>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/rooms/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data
        .map((e) => Room.fromJson({'property_id': propertyId, ...(e as Map<String, dynamic>)}))
        .toList();
  }

  Future<Room> get(String id) async {
    final body = await _client.get('/pg/rooms/$id');
    return Room.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Room> create({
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
    final data = <String, dynamic>{
      'propertyId': propertyId,
      'roomNumber': roomNumber,
      'type': type,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'isAc': isAc,
    };
    if (floor != null) data['floor'] = floor;
    if (amenities != null) data['amenities'] = amenities;
    if (description != null) data['description'] = description;
    final body = await _client.post('/pg/rooms', data: data);
    return Room.fromJson(body['data'] as Map<String, dynamic>);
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
    final data = <String, dynamic>{
      'propertyId': propertyId,
      'roomNumber': roomNumber,
      'type': type,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'isAc': isAc,
    };
    if (floor != null) data['floor'] = floor;
    if (amenities != null) data['amenities'] = amenities;
    if (description != null) data['description'] = description;
    await _client.put('/pg/rooms/$id', data: data);
  }

  Future<void> setMaintenance(String id) async {
    await _client.post('/pg/rooms/$id/maintenance');
  }

  Future<void> endMaintenance(String id) => _client.delete('/pg/rooms/$id/maintenance');

  Future<void> delete(String id) async {
    await _client.delete('/pg/rooms/$id');
  }
}
