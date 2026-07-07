import 'dart:io';
import 'package:dio/dio.dart';
import '../core/network/dio_client.dart';
import '../models/gallery_model.dart';

class GalleryService {
  final DioClient _dioClient = DioClient();

  // ─── POST /galleries (Admin) ───────────────────────────────
  Future<GalleryModel> uploadGallery(int courseId, File imageFile) async {
    String fileName = imageFile.path.split('/').last.split('\\').last;
    
    FormData formData = FormData.fromMap({
      'course_id': courseId,
      'image': await MultipartFile.fromFile(imageFile.path, filename: fileName),
    });

    final response = await _dioClient.post('/galleries', data: formData);
    
    if (response.data['success'] == true) {
      return GalleryModel.fromJson(response.data['data']);
    }
    throw Exception(response.data['message'] ?? 'Gagal mengupload gambar gallery.');
  }

  // ─── DELETE /galleries/:id (Admin) ─────────────────────────
  Future<void> deleteGallery(int id) async {
    final response = await _dioClient.delete('/galleries/$id');
    
    if (response.data['success'] != true) {
      throw Exception('Gagal menghapus gambar gallery.');
    }
  }
}
