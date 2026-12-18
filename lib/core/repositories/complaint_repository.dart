import '../../data/models/complaint.dart';
import '../network/api_client.dart';

class ComplaintRepository {
  ComplaintRepository(this._client);

  final ApiClient _client;

  Future<List<Complaint>> list() async {
    final body = await _client.get('/pg/complaints');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Complaint.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Complaint> get(String id) async {
    final body = await _client.get('/pg/complaints/$id');
    return Complaint.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> updateStatus(String id, String status, {String? resolution, bool notifyWhatsapp = false}) async {
    await _client.post('/pg/complaints/$id/status', data: {
      'status': status,
      'resolution': resolution,
      if (notifyWhatsapp) 'notify_whatsapp': true,
    });
  }

  Future<void> reply(String id, String message) async {
    await _client.post('/pg/complaints/$id/reply', data: {'message': message});
  }
}
