import '../../data/models/invoice.dart';
import '../network/api_client.dart';

class InvoiceRepository {
  InvoiceRepository(this._client);

  final ApiClient _client;

  Future<List<Invoice>> list() async {
    final body = await _client.get('/pg/invoices');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Invoice.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String bookingId,
    required double amount,
    required String dueDate,
    required String billingPeriod,
  }) async {
    await _client.post('/pg/invoices', data: {
      'bookingId': bookingId,
      'amount': amount,
      'dueDate': dueDate,
      'billingPeriod': billingPeriod,
    });
  }
}
