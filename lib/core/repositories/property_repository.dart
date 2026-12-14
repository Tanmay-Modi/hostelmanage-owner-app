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

  /// Which payment methods tenants see on the booking-payment screen — cash
  /// is always force-enabled server-side regardless of what's sent here, so
  /// it's never included in [paymentMethods].
  Future<void> updatePaymentMethods(String propertyId, Map<String, bool> paymentMethods, {String? upiId}) async {
    await _client.patch('/pg/properties/$propertyId/payment-methods', data: {
      'paymentMethods': paymentMethods,
      'upiId': upiId,
    });
  }
}
