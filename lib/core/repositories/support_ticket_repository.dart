import '../providers/paged.dart';
import '../../data/models/support_ticket.dart';
import '../network/api_client.dart';

class SupportTicketRepository {
  SupportTicketRepository(this._client);

  final ApiClient _client;

  Future<PageOf<SupportTicket>> page(int page) async =>
      pageOf(await _client.get('/pg/support-tickets', queryParameters: {'page': '$page', 'per_page': '25'}), SupportTicket.fromJson);

  Future<SupportTicket> get(String id) async {
    final body = await _client.get('/pg/support-tickets/$id');
    return SupportTicket.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> create({required String title, required String description, required String priority}) async {
    await _client.post('/pg/support-tickets', data: {'title': title, 'description': description, 'priority': priority});
  }

  Future<void> reply(String id, String message) async {
    await _client.post('/pg/support-tickets/$id/reply', data: {'message': message});
  }
}
