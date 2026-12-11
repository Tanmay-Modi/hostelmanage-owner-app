import '../../data/models/food_menu_item.dart';
import '../network/api_client.dart';

class FoodMenuRepository {
  FoodMenuRepository(this._client);

  final ApiClient _client;

  Future<List<FoodMenuItem>> list() async {
    final body = await _client.get('/pg/food-menu');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => FoodMenuItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String propertyId,
    required String itemName,
    required String mealType,
    bool isVeg = true,
    List<String> daysOfWeek = const [],
  }) async {
    await _client.post('/pg/food-menu', data: {
      'propertyId': propertyId,
      'itemName': itemName,
      'mealType': mealType,
      'isVeg': isVeg,
      'daysOfWeek': daysOfWeek,
    });
  }

  Future<void> update({
    required String id,
    required String itemName,
    required String mealType,
    required String status,
    bool isVeg = true,
    List<String> daysOfWeek = const [],
  }) async {
    await _client.put('/pg/food-menu/$id', data: {
      'itemName': itemName,
      'mealType': mealType,
      'status': status,
      'isVeg': isVeg,
      'daysOfWeek': daysOfWeek,
    });
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/food-menu/$id');
  }
}
