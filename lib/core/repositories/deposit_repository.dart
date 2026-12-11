import '../../data/models/deposit.dart';
import '../network/api_client.dart';

class DepositRepository {
  DepositRepository(this._client);

  final ApiClient _client;

  Future<List<Deposit>> list() async {
    final body = await _client.get('/pg/deposits');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Deposit.fromJson(e as Map<String, dynamic>)).toList();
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
