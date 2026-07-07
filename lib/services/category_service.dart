import '../core/network/dio_client.dart';
import '../models/category_model.dart';

class CategoryService {
  final DioClient _dioClient = DioClient();

  List<CategoryModel> _parseList(dynamic data) {
    if (data is List) {
      return data.map((i) => CategoryModel.fromJson(i)).toList();
    }
    return [];
  }

  // ─── GET /categories ───────────────────────────────────────
  Future<List<CategoryModel>> getCategories() async {
    final response = await _dioClient.get('/categories');
    
    if (response.data['success'] == true) {
      return _parseList(response.data['data']);
    }
    throw Exception('Gagal memuat kategori.');
  }

  // ─── POST /categories (Admin) ──────────────────────────────
  Future<CategoryModel> createCategory(String name) async {
    final response = await _dioClient.post('/categories', data: {'name': name});
    
    if (response.data['success'] == true) {
      return CategoryModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal membuat kategori.');
  }

  // ─── PUT /categories/:id (Admin) ───────────────────────────
  Future<CategoryModel> updateCategory(int id, String name) async {
    final response = await _dioClient.put('/categories/$id', data: {'name': name});
    
    if (response.data['success'] == true) {
      return CategoryModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal memperbarui kategori.');
  }

  // ─── DELETE /categories/:id (Admin) ────────────────────────
  Future<void> deleteCategory(int id) async {
    final response = await _dioClient.delete('/categories/$id');
    
    if (response.data['success'] != true) {
      throw Exception('Gagal menghapus kategori.');
    }
  }
}
