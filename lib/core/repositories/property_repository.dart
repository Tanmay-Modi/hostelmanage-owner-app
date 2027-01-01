import '../../data/models/property.dart';
import '../network/api_client.dart';

class PropertyRepository {
  PropertyRepository(this._client);

  final ApiClient _client;

  /// Also doubles as the session-bootstrap validation call (there is no
  /// dedicated `/api/pg/me` endpoint) — a 401 here means the stored token
  /// is no longer valid.
  Future<List<Property>> listMyProperties() async {
    final body = await _client.get('/pg/properties');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Property.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Adds another hostel to this owner's account, on its own free trial.
  /// Returns the new hostel's id.
  Future<String> create({
    required String name,
    required String categoryId,
    required String address,
    required String city,
    required String state,
    required String pincode,
    String? idempotencyKey,
  }) async {
    final body = await _client.post('/pg/properties', data: {
      'name': name,
      'categoryId': categoryId,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
    }, idempotencyKey: idempotencyKey);
    return (body['data'] as Map<String, dynamic>)['id'] as String;
  }

  /// Which payment methods tenants see on the booking-payment screen — cash
  /// is always force-enabled server-side regardless of what's sent here, so
  /// it's never included in [paymentMethods].
  Future<void> updatePaymentMethods(String propertyId, Map<String, bool> paymentMethods, {String? upiId}) async {
    await _client.forHostel(() async => propertyId).patch('/pg/properties/$propertyId/payment-methods', data: {
      'paymentMethods': paymentMethods,
      'upiId': upiId,
    });
  }
}
