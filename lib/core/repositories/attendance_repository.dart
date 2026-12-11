import '../../data/models/attendance_summary.dart';
import '../network/api_client.dart';

class AttendanceRepository {
  AttendanceRepository(this._client);

  final ApiClient _client;

  Future<List<AttendanceSummaryRow>> monthlySummary(String month) async {
    final body = await _client.get('/pg/attendance/summary', queryParameters: {'month': month});
    final data = body['data'] as Map<String, dynamic>;
    final rows = (data['summary'] as List?) ?? const [];
    return rows.map((e) => AttendanceSummaryRow.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> mark({required String staffId, required String date, required String status, String? notes}) async {
    await _client.post('/pg/attendance', data: {
      'staffId': staffId,
      'date': date,
      'status': status,
      'notes': notes,
    });
  }
}
