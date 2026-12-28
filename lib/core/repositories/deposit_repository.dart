import '../providers/paged.dart';
import '../../data/models/deposit.dart';
import '../network/api_client.dart';

class DepositRepository {
  DepositRepository(this._client);

  final ApiClient _client;

  Future<PageOf<Deposit>> page(int page, {int perPage = 25}) async =>
      pageOf(await _client.get('/pg/deposits', queryParameters: {'page': '$page', 'per_page': '$perPage'}), Deposit.fromJson);

  Future<List<Deposit>> list() => allPages((n) => page(n, perPage: 50));

  /// Money of the deposit given back to the tenant.
  Future<void> refund(String id, {required double amount, required String paymentMethod, required String refundedOn, String? transactionId}) =>
      _client.post('/pg/deposits/$id/refunds', data: {
        'amount': amount,
        'paymentMethod': paymentMethod,
        'refundedOn': refundedOn,
        'transactionId': transactionId,
      });

  /// With the tenant's id and what is left of the deposit.
  Future<Deposit> get(String id) async {
    final body = await _client.get('/pg/deposits/$id');
    return Deposit.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String tenantId,
    required double amount,
    required String paymentMethod,
    required String collectedOn,
    String? transactionId,
    String? notes,
  }) async {
    await _client.post('/pg/deposits', data: {
      'tenantId': tenantId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'collectedOn': collectedOn,
      'transactionId': transactionId,
      'notes': notes,
    });
  }
}
