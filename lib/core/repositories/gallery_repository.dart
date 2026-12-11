import 'package:dio/dio.dart';

import '../../data/models/gallery_image.dart';
import '../network/api_client.dart';

class GalleryRepository {
  GalleryRepository(this._client);

  final ApiClient _client;

  Future<List<GalleryImage>> list() async {
    final body = await _client.get('/pg/gallery');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => GalleryImage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> upload(List<String> filePaths) async {
    final formData = FormData();
    for (final path in filePaths) {
      formData.files.add(MapEntry('images[]', await MultipartFile.fromFile(path)));
    }
    await _client.post('/pg/gallery/upload', data: formData);
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/gallery/$id');
  }

  Future<void> setCover(String id) async {
    await _client.post('/pg/gallery/$id/cover');
  }
}
