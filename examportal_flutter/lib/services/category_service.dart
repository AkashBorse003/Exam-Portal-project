import '../models/category.dart';
import 'api_client.dart';

class CategoryService {
  CategoryService(this._api);
  final ApiClient _api;

  Future<List<Category>> getCategories() async {
    final data = await _api.get('/category/') as List;
    return data.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> addCategory(Category c) => _api.post('/category/', c.toJson());
}
