import '../../data/models/app_notification.dart';
import '../network/api_client.dart';

class NotificationRepository {
  NotificationRepository(this._client);

  final ApiClient _client;

  Future<List<AppNotification>> list() async {
    final body = await _client.get('/pg/notifications');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<int> unreadCount() async {
    final body = await _client.get('/pg/notifications/unread-count');
    return (body['data']['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<void> markRead(String id) async {
    await _client.post('/pg/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _client.post('/pg/notifications/mark-all-read');
  }
}
