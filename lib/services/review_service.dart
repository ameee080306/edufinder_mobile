import '../core/network/dio_client.dart';
import '../models/review_model.dart';

class ReviewService {
  final DioClient _dioClient = DioClient();

  // ─── GET /reviews (Admin & User) ───────────────────────────
  Future<List<ReviewModel>> getAllReviews() async {
    final response = await _dioClient.get('/reviews');
    if (response.data['success'] == true) {
      final data = response.data['data'];
      if (data is List) {
        return data.map((i) => ReviewModel.fromJson(i)).toList();
      }
    }
    throw Exception(response.data['message'] ?? 'Gagal memuat ulasan.');
  }

  // ─── POST /reviews (User) ──────────────────────────────────
  Future<ReviewModel> createReview({
    required int courseId,
    required double rating,
    required String comment,
  }) async {
    final response = await _dioClient.post('/reviews', data: {
      'course_id': courseId,
      'rating': rating,
      'comment': comment,
    });
    
    if (response.data['success'] == true) {
      return ReviewModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal mengirim review.');
  }

  // Helper method matching detail page signature
  Future<ReviewModel> submitReview({
    required int courseId,
    required double rating,
    required String comment,
  }) async {
    return createReview(courseId: courseId, rating: rating, comment: comment);
  }

  // ─── DELETE /reviews/:id (Admin) ───────────────────────────
  Future<void> deleteReview(int id) async {
    final response = await _dioClient.delete('/reviews/$id');
    
    if (response.data['success'] != true) {
      throw Exception('Gagal menghapus review.');
    }
  }

  // ─── PUT /reviews/:id (User) ───────────────────────────────
  Future<ReviewModel> updateReview({
    required int reviewId,
    required double rating,
    required String comment,
  }) async {
    final response = await _dioClient.put('/reviews/$reviewId', data: {
      'rating': rating,
      'comment': comment,
    });
    
    if (response.data['success'] == true) {
      return ReviewModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal memperbarui review.');
  }
}

