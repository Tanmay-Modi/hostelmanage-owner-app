import '../../data/models/visit_booking.dart';
import '../network/api_client.dart';

class VisitBookingRepository {
  VisitBookingRepository(this._client);

  final ApiClient _client;

  Future<List<VisitBooking>> list() async {
    final body = await _client.get('/pg/book-visits');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => VisitBooking.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String propertyId,
    required String visitorName,
    required String mobileNumber,
    required String visitDate,
    required String visitTime,
    String? email,
    int numberOfVisitors = 1,
    String? notes,
  }) async {
    await _client.post('/pg/book-visits', data: {
      'propertyId': propertyId,
      'visitorName': visitorName,
      'mobileNumber': mobileNumber,
      'visitDate': visitDate,
      'visitTime': visitTime,
      'email': email,
      'numberOfVisitors': numberOfVisitors,
      'notes': notes,
    });
  }

  Future<void> approve(String id) async {
    await _client.post('/pg/book-visits/$id/approve');
  }

  Future<void> reject(String id, {String? remark}) async {
    await _client.post('/pg/book-visits/$id/reject', data: {'remark': remark});
  }

  Future<void> complete(String id) async {
    await _client.post('/pg/book-visits/$id/complete');
  }

  Future<void> cancel(String id, {String? remark}) async {
    await _client.post('/pg/book-visits/$id/cancel', data: {'remark': remark});
  }
}
