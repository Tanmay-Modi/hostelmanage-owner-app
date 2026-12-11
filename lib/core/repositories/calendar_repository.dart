import '../../data/models/calendar_event.dart';
import '../network/api_client.dart';

class CalendarRepository {
  CalendarRepository(this._client);

  final ApiClient _client;

  Future<List<CalendarEvent>> events({String view = 'week'}) async {
    final body = await _client.get('/pg/calendar', queryParameters: {'view': view});
    final data = body['data'] as Map<String, dynamic>;
    final events = (data['events'] as List?) ?? const [];
    return events.map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>)).toList();
  }
}
