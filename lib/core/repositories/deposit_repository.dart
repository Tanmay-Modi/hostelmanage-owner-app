import '../../data/models/deposit.dart';
import '../network/api_client.dart';

class DepositRepository {
  DepositRepository(this._client);

  final ApiClient _client;

  Future<List<Deposit>> list() async {
    final all = <Deposit>[];
    var page = 1;
    while (true) {
      final body = await _client.get('/pg/deposits', queryParameters: {'page': '$page', 'per_page': '50'});
      final data = (body['data'] as List?) ?? const [];
      all.addAll(data.map((e) => Deposit.fromJson(e as Map<String, dynamic>)));
      final total = ((body['pagination'] as Map?)?['total'] as num?)?.toInt() ?? all.length;
      if (all.length >= total || data.isEmpty) return all;
      page++;
    }
  }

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
