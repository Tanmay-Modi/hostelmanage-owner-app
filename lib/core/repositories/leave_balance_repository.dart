import '../../data/models/leave_balance.dart';
import '../network/api_client.dart';

class LeaveBalanceRepository {
  LeaveBalanceRepository(this._client);

  final ApiClient _client;

  Future<List<LeaveBalance>> list({int? year}) async {
    final body = await _client.get('/pg/leave-balances', queryParameters: year != null ? {'year': year} : null);
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => LeaveBalance.fromJson(e as Map<String, dynamic>)).toList();
  }
}
