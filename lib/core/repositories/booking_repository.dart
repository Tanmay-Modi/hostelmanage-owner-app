import '../../data/models/booking.dart';
import '../network/api_client.dart';

class BookingRepository {
  BookingRepository(this._client);

  final ApiClient _client;

  Future<List<Booking>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/bookings/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> approve(String id) async {
    await _client.post('/pg/bookings/$id/approve');
  }

  Future<void> reject(String id, {String? reason}) async {
    await _client.post('/pg/bookings/$id/reject', data: {'reason': reason});
  }

  Future<void> checkout(String id) async {
    await _client.post('/pg/bookings/$id/checkout');
  }
}
