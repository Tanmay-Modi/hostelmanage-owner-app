import '../../data/models/kyc_document.dart';
import '../network/api_client.dart';

class KycRepository {
  KycRepository(this._client);

  final ApiClient _client;

  Future<List<KycDocument>> list() async {
    final body = await _client.get('/pg/kyc-documents');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => KycDocument.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<KycDocument> get(String id) async {
    final body = await _client.get('/pg/kyc-documents/$id');
    return KycDocument.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> reviewSlot(
    String id,
    String slot, {
    required String status,
    String? documentNumber,
    String? issuedBy,
    String? notes,
  }) async {
    await _client.post('/pg/kyc-documents/$id/slots/$slot/review', data: {
      'status': status,
      'document_number': documentNumber,
      'issued_by': issuedBy,
      'notes': notes,
    });
  }
}
