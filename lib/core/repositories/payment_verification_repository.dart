import '../../data/models/payment_verification.dart';
import '../network/api_client.dart';

class PaymentVerificationRepository {
  PaymentVerificationRepository(this._client);

  final ApiClient _client;

  Future<List<PaymentVerificationItem>> list() async {
    final body = await _client.get('/pg/payment-verifications');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => PaymentVerificationItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> approve(String id) async {
    await _client.post('/pg/payment-verifications/$id/approve');
  }

  Future<void> reject(String id, String reason) async {
    await _client.post('/pg/payment-verifications/$id/reject', data: {'reason': reason});
  }
}
