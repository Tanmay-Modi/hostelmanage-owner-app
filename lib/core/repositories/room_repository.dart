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
}
