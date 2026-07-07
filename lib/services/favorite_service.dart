import '../core/network/dio_client.dart';
import '../models/course_model.dart';

class FavoriteService {
  final DioClient _dioClient = DioClient();

  List<CourseModel> _parseList(dynamic data) {
    if (data is List) {
      return data.map((i) => CourseModel.fromJson(i)).toList();
    }
    return [];
  }

  // ─── GET /favorites ─────────────────────────────────────────
  Future<List<CourseModel>> getFavorites() async {
    final response = await _dioClient.get('/favorites');
    if (response.data['success'] == true) {
      return _parseList(response.data['data']);
    }
    throw Exception('Gagal memuat data favorit.');
  }

  // ─── POST /favorites ────────────────────────────────────────
  Future<void> addFavorite(int courseId) async {
    final response = await _dioClient.post('/favorites', data: {
      'course_id': courseId,
    });
    if (response.data['success'] != true) {
      throw Exception('Gagal menambahkan ke favorit.');
    }
  }

  // ─── DELETE /favorites/:courseId ────────────────────────────
  Future<void> removeFavorite(int courseId) async {
    final response = await _dioClient.delete('/favorites/$courseId');
    if (response.data['success'] != true) {
      throw Exception('Gagal menghapus dari favorit.');
    }
  }
}
