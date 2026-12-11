import '../../data/models/property_report.dart';
import '../network/api_client.dart';

class ReportRepository {
  ReportRepository(this._client);

  final ApiClient _client;

  /// Defaults to the current calendar month when [from]/[to] aren't given,
  /// matching the backend's own default.
  Future<PropertyReport> summary(String propertyId, {String? from, String? to}) async {
    final body = await _client.get(
      '/pg/reports/summary/$propertyId',
      queryParameters: {if (from != null) 'from': from, if (to != null) 'to': to},
    );
    return PropertyReport.fromJson(body['data'] as Map<String, dynamic>);
  }
}
