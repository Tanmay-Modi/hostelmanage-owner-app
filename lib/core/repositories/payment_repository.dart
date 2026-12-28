import '../../data/models/payment.dart';
import '../network/api_client.dart';

class PaymentRepository {
  PaymentRepository(this._client);

  final ApiClient _client;

  /// The payments from [since] on, plus every bill that is still open however
  /// old it is. With [tenantId] everything of that tenant instead.
  Future<List<Payment>> listByProperty(String propertyId, {DateTime? since, String? tenantId}) async {
    final all = <String, Payment>{};
    var page = 1;
    var seen = 0;
    while (true) {
      final body = await _client.get('/pg/payments/property/$propertyId', queryParameters: {
        'page': '$page',
        'per_page': '200',
        if (since != null) 'since': '${since.year}-${since.month.toString().padLeft(2, '0')}',
        'tenant_id': ?tenantId,
      });
      final data = (body['data'] as List?) ?? const [];
      seen += data.length;
      for (final e in data) {
        final p = Payment.fromJson(e as Map<String, dynamic>);
        all[p.id] = p;
      }
      final pagination = body['pagination'] as Map?;
      final total = (pagination?['total'] as num? ?? body['total'] as num?)?.toInt() ?? data.length;
      if (seen >= total || data.isEmpty) break;
      page++;
    }
    return all.values.toList();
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
    bool isPaid = true,
    String? idempotencyKey,
  }) async {
    final body = await _client.post('/pg/payments', idempotencyKey: idempotencyKey, data: {
      'is_paid': isPaid,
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

  /// Adds money to the bill [id] itself.
  Future<Map<String, dynamic>> receive(
    String id, {
    required double amount,
    required String paymentMethod,
    required String paidAt,
    String? transactionId,
    String? notes,
    bool notifyWhatsapp = false,
    String? idempotencyKey,
  }) async {
    final body = await _client.post('/pg/payments/$id/receive', idempotencyKey: idempotencyKey, data: {
      'amount': amount,
      'paymentMethod': paymentMethod,
      'paidAt': paidAt,
      'transactionId': transactionId,
      'notes': notes,
      if (notifyWhatsapp) 'notify_whatsapp': true,
    });
    return body['data'] as Map<String, dynamic>? ?? {};
  }

  /// Takes back the last money recorded for a bill.
  Future<void> undo(String id, String reason) => _client.post('/pg/payments/$id/undo', data: {'reason': reason});

  Future<void> recordRefund(String id, {required String method, String? reference}) =>
      _client.post('/pg/payment-verifications/$id/refund', data: {'method': method, 'reference': reference});

  Future<Map<String, dynamic>> remind(String propertyId, {String? tenantId}) async {
    final body = await _client.post('/pg/payments/remind', data: {
      'property_id': propertyId,
      if (tenantId != null) 'tenant_id': tenantId,
    });
    return body['data'] as Map<String, dynamic>? ?? {};
  }
}
