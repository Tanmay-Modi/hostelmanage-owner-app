import '../../data/models/payment.dart';
import '../network/api_client.dart';

class PaymentRepository {
  PaymentRepository(this._client);

  final ApiClient _client;

  Future<List<Payment>> listByProperty(String propertyId) async {
    final all = <Payment>[];
    var page = 1;
    while (true) {
      final body = await _client.get('/pg/payments/property/$propertyId', queryParameters: {'page': '$page', 'per_page': '200'});
      final data = (body['data'] as List?) ?? const [];
      all.addAll(data.map((e) => Payment.fromJson(e as Map<String, dynamic>)));
      final pagination = body['pagination'] as Map?;
      final total = (pagination?['total'] as num? ?? body['total'] as num?)?.toInt() ?? data.length;
      if (all.length >= total || data.isEmpty) break;
      page++;
    }
    return all;
  }

  Future<Map<String, dynamic>> create({
    required String bookingId,
    required double amount,
    required String dueDate,
    required String paymentMethod,
    String? billingPeriod,
    String? paidAt,
    String? transactionId,
    String? notes,
    bool notifyWhatsapp = false,
  }) async {
    final body = await _client.post('/pg/payments', data: {
      'bookingId': bookingId,
      'amount': amount,
      'dueDate': dueDate,
      'paymentMethod': paymentMethod,
      'billingPeriod': billingPeriod,
      'paidAt': paidAt,
      'transactionId': transactionId,
      'notes': notes,
      if (notifyWhatsapp) 'notify_whatsapp': true,
    });
    return body['data'] as Map<String, dynamic>? ?? {};
  }

  Future<Map<String, dynamic>> remind(String propertyId, {String? tenantId}) async {
    final body = await _client.post('/pg/payments/remind', data: {
      'property_id': propertyId,
      if (tenantId != null) 'tenant_id': tenantId,
    });
    return body['data'] as Map<String, dynamic>? ?? {};
  }
}
