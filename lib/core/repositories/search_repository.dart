import '../../data/models/search_result.dart';
import '../network/api_client.dart';

/// Talks to `/api/pg/search` — the mobile counterpart of the web's
/// Admin\Controller\HostelOwner\SearchController, returning each result's
/// raw entity `id` instead of a web page URL, so the app can route to its
/// own existing detail screens.
class SearchRepository {
  SearchRepository(this._client);

  final ApiClient _client;

  Future<List<SearchGroup>> search(String query) async {
    final body = await _client.get('/pg/search', queryParameters: {'q': query});
    final groups = (body['data']?['groups'] as List?) ?? const [];
    return groups.map((e) => SearchGroup.fromJson(e as Map<String, dynamic>)).toList();
  }
}
