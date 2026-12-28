import '../providers/paged.dart';
import '../../data/models/complaint.dart';
import '../network/api_client.dart';

class ComplaintRepository {
  ComplaintRepository(this._client);

  final ApiClient _client;

  /// Everything that still has to be solved.
  Future<List<Complaint>> open() async => (await allPages((n) => _page('open', n, 50))).where((c) => c.isOpen).toList();

  /// Solved ones, page by page.
  Future<PageOf<Complaint>> closed(int page) => _page('closed', page, 25);

  Future<PageOf<Complaint>> _page(String state, int page, int perPage) async =>
      pageOf(await _client.get('/pg/complaints', queryParameters: {'state': state, 'page': '$page', 'per_page': '$perPage'}), Complaint.fromJson);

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
