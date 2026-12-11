import '../../data/models/review.dart';
import '../network/api_client.dart';

class ReviewRepository {
  ReviewRepository(this._client);

  final ApiClient _client;

  Future<List<Review>> list() async {
    final body = await _client.get('/pg/reviews');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Review.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> approve(String id) async {
    await _client.post('/pg/reviews/$id/approve');
  }

  Future<void> reject(String id) async {
    await _client.post('/pg/reviews/$id/reject');
  }

  Future<void> reply(String id, String reply) async {
    await _client.post('/pg/reviews/$id/reply', data: {'reply': reply});
  }
}
