import '../../data/models/ac_meter.dart';
import '../network/api_client.dart';

class AcMeterRepository {
  AcMeterRepository(this._client);

  final ApiClient _client;

  Future<List<AcMeter>> list() async {
    final body = await _client.get('/pg/ac-meters');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => AcMeter.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String meterCode,
    required String roomId,
    required double previousReading,
    required double currentReading,
    required double ratePerUnit,
    required String readingDate,
  }) async {
    await _client.post('/pg/ac-meters', data: {
      'meterCode': meterCode,
      'roomId': roomId,
      'previousReading': previousReading,
      'currentReading': currentReading,
      'ratePerUnit': ratePerUnit,
      'readingDate': readingDate,
    });
  }

  Future<void> update({
    required String id,
    required String meterCode,
    required String roomId,
    required double previousReading,
    required double currentReading,
    required double ratePerUnit,
    required String readingDate,
    required String status,
  }) async {
    await _client.put('/pg/ac-meters/$id', data: {
      'meterCode': meterCode,
      'roomId': roomId,
      'previousReading': previousReading,
      'currentReading': currentReading,
      'ratePerUnit': ratePerUnit,
      'readingDate': readingDate,
      'status': status,
    });
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/ac-meters/$id');
  }

  Future<void> pay(String id) async {
    await _client.post('/pg/ac-meters/$id/pay');
  }
}
