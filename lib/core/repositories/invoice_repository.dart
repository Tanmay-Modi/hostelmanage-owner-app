import '../providers/paged.dart';
import '../../data/models/invoice.dart';
import '../network/api_client.dart';

class InvoiceRepository {
  InvoiceRepository(this._client);

  final ApiClient _client;

  Future<PageOf<Invoice>> page(int page) async =>
      pageOf(await _client.get('/pg/invoices', queryParameters: {'page': '$page', 'per_page': '25'}), Invoice.fromJson);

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
