import 'dart:io';
import 'package:dio/dio.dart';
import '../core/network/dio_client.dart';
import '../models/course_model.dart';

class CourseService {
  final DioClient _dioClient = DioClient();

  List<CourseModel> _parseList(dynamic data) {
    if (data is List) {
      return data.map((i) => CourseModel.fromJson(i)).toList();
    }
    return [];
  }

  // ─── GET /courses ──────────────────────────────────────────
  Future<List<CourseModel>> getCourses({
    String? search,
    int? categoryId,
    String? sortBy, // price_asc, price_desc, rating, newest, name
  }) async {
    final response = await _dioClient.get('/courses', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null) 'category_id': categoryId,
      if (sortBy != null) 'sort_by': sortBy,
    });

    if (response.data['success'] == true) {
      return _parseList(response.data['data']);
    }
    throw Exception('Gagal memuat data tempat les.');
  }

  // Helper methods that use getCourses under the hood (assuming backend sorting or local sorting)
  Future<List<CourseModel>> getTopRated() async {
    // If backend doesn't support sort_by='rating', we fetch all and sort locally
    final courses = await getCourses(sortBy: 'rating');
    // Local sort fallback
    courses.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return courses.take(5).toList();
  }

  Future<List<CourseModel>> getNewest() async {
    final courses = await getCourses(sortBy: 'newest');
    // Local sort fallback (assuming id is auto-increment or we have createdAt)
    courses.sort((a, b) => b.id.compareTo(a.id));
    return courses.take(5).toList();
  }

  // ─── GET /courses/:id ──────────────────────────────────────
  Future<CourseModel> getCourseDetail(int id) async {
    final response = await _dioClient.get('/courses/$id');

    if (response.data['success'] == true) {
      return CourseModel.fromJson(response.data['data']);
    }
    throw Exception('Gagal memuat detail tempat les.');
  }

  // ─── POST /courses (Admin) ─────────────────────────────────
  Future<CourseModel> createCourse({
    required int categoryId,
    required String name,
    String? description,
    String? address,
    String? phone,
    String? price,
    String? facilities,
    String? operatingHours,
    File? thumbnail,
  }) async {
    Map<String, dynamic> data = {
      'category_id': categoryId,
      'name': name,
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (price != null) 'price': price,
      if (facilities != null) 'facilities': facilities,
      if (operatingHours != null) 'operating_hours': operatingHours,
    };

    if (thumbnail != null) {
      String fileName = thumbnail.path.split('/').last.split('\\').last;
      data['thumbnail'] = await MultipartFile.fromFile(thumbnail.path, filename: fileName);
    }

    FormData formData = FormData.fromMap(data);

    final response = await _dioClient.post('/courses', data: formData);

    if (response.data['success'] == true) {
      return CourseModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal membuat tempat les.');
  }

  // ─── PUT /courses/:id (Admin) ──────────────────────────────
  Future<CourseModel> updateCourse({
    required int id,
    required int categoryId,
    required String name,
    String? description,
    String? address,
    String? phone,
    String? price,
    String? facilities,
    String? operatingHours,
    File? thumbnail,
  }) async {
    Map<String, dynamic> data = {
      '_method': 'PUT',
      'category_id': categoryId,
      'name': name,
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (price != null) 'price': price,
      if (facilities != null) 'facilities': facilities,
      if (operatingHours != null) 'operating_hours': operatingHours,
    };

    if (thumbnail != null) {
      String fileName = thumbnail.path.split('/').last.split('\\').last;
      data['thumbnail'] = await MultipartFile.fromFile(thumbnail.path, filename: fileName);
    }

    FormData formData = FormData.fromMap(data);

    final response = await _dioClient.post('/courses/$id', data: formData); // using POST with _method=PUT

    if (response.data['success'] == true) {
      return CourseModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal memperbarui tempat les.');
  }

  // ─── DELETE /courses/:id (Admin) ──────────────────────────
  Future<void> deleteCourse(int id) async {
    final response = await _dioClient.delete('/courses/$id');
    if (response.data['success'] != true) {
      throw Exception('Gagal menghapus tempat les.');
    }
  }
}
