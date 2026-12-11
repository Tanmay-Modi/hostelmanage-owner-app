import '../../data/models/subscription_status.dart';
import '../network/api_client.dart';

class SubscriptionRepository {
  SubscriptionRepository(this._client);

  final ApiClient _client;

  Future<SubscriptionStatus> status() async {
    final body = await _client.get('/pg/subscription/status');
    return SubscriptionStatus.fromJson(body['data'] as Map<String, dynamic>);
  }
}
