import '../../data/models/payment.dart';
import '../network/api_client.dart';

class PaymentRepository {
  PaymentRepository(this._client);

  final ApiClient _client;

  Future<List<Payment>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/payments/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String bookingId,
    required double amount,
    required String dueDate,
    required String paymentMethod,
    String? billingPeriod,
    String? paidAt,
    String? transactionId,
    String? notes,
  }) async {
    await _client.post('/pg/payments', data: {
      'bookingId': bookingId,
      'amount': amount,
      'dueDate': dueDate,
      'paymentMethod': paymentMethod,
      'billingPeriod': billingPeriod,
      'paidAt': paidAt,
      'transactionId': transactionId,
      'notes': notes,
    });
  }
}
