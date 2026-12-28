import '../../data/models/booking.dart';
import '../../data/models/settlement.dart';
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

  /// The unpaid bills and the deposit of a stay that ends, today or on the day
  /// the tenant asked for.
  Future<StaySettlement> settlement(String id, {bool moveOutRequest = false}) async {
    final body = await _client.get('/pg/bookings/$id/settlement', queryParameters: {if (moveOutRequest) 'move_out_request': '1'});
    return StaySettlement.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Ends the stay and settles [money] `now` or `later`. Refused when the
  /// amounts changed since [money] was loaded. Returns what was done, in words.
  Future<String> settle(StaySettlement money, {required String choice, bool moveOutRequest = false, String? method, String? refundedOn, String? reference}) async {
    final body = await _client.post('/pg/bookings/${money.bookingId}/settlement', data: {
      'settle': choice,
      'move_out_request': moveOutRequest,
      'shown_owed': money.owed,
      'shown_held': money.held,
      'payment_method': method,
      'refunded_on': refundedOn,
      'transaction_id': reference,
    });
    return body['message'] as String? ?? 'Saved';
  }

  Future<void> checkout(String id) async {
    await _client.post('/pg/bookings/$id/checkout');
  }
}
