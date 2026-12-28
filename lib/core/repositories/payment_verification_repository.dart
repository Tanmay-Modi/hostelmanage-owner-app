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

  Future<List<PaymentVerificationItem>> refundsDue() async {
    final body = await _client.get('/pg/payment-verifications/history');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => PaymentVerificationItem.fromJson(e as Map<String, dynamic>)).where((e) => e.canBeRefunded).toList();
  }

  /// [referenceChecked]: the owner knows the reference was used before.
  Future<void> approve(String id, {bool referenceChecked = false}) async {
    await _client.post('/pg/payment-verifications/$id/approve', data: {if (referenceChecked) 'reference_checked': true});
  }

  Future<void> reject(String id, String reason) async {
    await _client.post('/pg/payment-verifications/$id/reject', data: {'reason': reason});
  }
}
