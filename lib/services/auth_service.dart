import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/dio_client.dart';
import '../core/storage/secure_storage.dart';
import '../models/user_model.dart';

class AuthService {
  final DioClient _dioClient = DioClient();
  final SecureStorage _storage = SecureStorage();
  
  static const String _userKey = 'cached_user';

  // ─────────────────── Login ──────────────────────────────
  Future<UserModel> login(String email, String password) async {
    final response = await _dioClient.post('/login', data: {
      'email': email.trim(),
      'password': password,
    });

    final data = response.data;
    if (data['success'] == true) {
      final token = data['token'] as String;
      await _storage.saveToken(token);

      final userData = data['user'] ?? data['data'];
      final user = UserModel.fromJson(userData);
      
      await _storage.saveUser(json.encode(user.toJson()));
      
      return user;
    } else {
      throw Exception(data['message'] ?? 'Email atau password salah.');
    }
  }

  // ─────────────────── Register ───────────────────────────
  Future<void> register(String name, String email, String phone, String password) async {
    final response = await _dioClient.post('/register', data: {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
      'password_confirmation': password,
    });

    final data = response.data;
    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Gagal mendaftar.');
    }
  }

  // ─────────────────── Logout ─────────────────────────────
  Future<void> logout() async {
    try {
      await _dioClient.post('/logout');
    } catch (_) {
      // Ignore network errors on logout
    }
    
    await _storage.deleteToken();
    await _storage.deleteUser();
  }

  // ─────────────────── GET /me ────────────────────────────
  Future<UserModel?> getMe() async {
    final token = await _storage.getToken();
    if (token == null) return null;

    try {
      final response = await _dioClient.get('/me');
      if (response.data['success'] == true) {
        final userData = response.data['data'] ?? response.data['user'];
        final user = UserModel.fromJson(userData);
        
        await _storage.saveUser(json.encode(user.toJson()));
        
        return user;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _storage.deleteToken();
        await _storage.deleteUser();
      }
    } catch (_) {}
    return null;
  }

  Future<UserModel?> getCachedUser() async {
    final str = await _storage.getUser();
    if (str == null) return null;
    try {
      return UserModel.fromJson(json.decode(str));
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasValidToken() async {
    final token = await _storage.getToken();
    return token != null;
  }

  // ─────────────────── PUT /profile ───────────────────────
  Future<UserModel> updateProfileInfo({
    required String name,
    required String email,
    required String phone,
  }) async {
    final response = await _dioClient.put('/profile', data: {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
    });

    if (response.data['success'] == true) {
      final userData = response.data['data'];
      final user = UserModel.fromJson(userData);
      
      await _storage.saveUser(json.encode(user.toJson()));
      
      return user;
    } else {
      throw Exception(response.data['message'] ?? 'Gagal memperbarui profil.');
    }
  }

  // ─────────────────── Upload Avatar ──────────────────────
  Future<UserModel> uploadAvatar(File imageFile) async {
    final bytes = await imageFile.length();
    if (bytes > 2 * 1024 * 1024) {
      throw Exception('Ukuran file terlalu besar. Maksimal 2 MB.');
    }

    String fileName = imageFile.path.split('/').last.split('\\').last;
    
    FormData formData = FormData.fromMap({
      '_method': 'PUT',
      'avatar': await MultipartFile.fromFile(imageFile.path, filename: fileName),
    });

    final response = await _dioClient.post('/profile', data: formData);

    if (response.data['success'] == true) {
      final userData = response.data['data'];
      final user = UserModel.fromJson(userData);
      
      await _storage.saveUser(json.encode(user.toJson()));
      
      return user;
    } else {
      throw Exception(response.data['message'] ?? 'Gagal mengupload foto.');
    }
  }

  // ─────────────────── Kelola User (Admin) ──────────────────
  Future<List<UserModel>> getAllUsers() async {
    final response = await _dioClient.get('/users');
    if (response.data['success'] == true) {
      final list = response.data['data'] as List;
      return list.map((i) => UserModel.fromJson(i)).toList();
    }
    throw Exception('Gagal memuat daftar user.');
  }

  Future<void> deleteUser(int id) async {
    final response = await _dioClient.delete('/users/$id');
    if (response.data['success'] != true) {
      throw Exception(response.data['message'] ?? 'Gagal menghapus user.');
    }
  }

  Future<void> changePassword(String newPassword) async {
    final response = await _dioClient.put('/profile', data: {
      'password': newPassword,
      'password_confirmation': newPassword,
    });
    if (response.data['success'] != true) {
      throw Exception(response.data['message'] ?? 'Gagal mengubah password.');
    }
  }

  Future<String?> getAdminContact() async {
    try {
      final response = await _dioClient.get('/admin-contact');
      if (response.data['success'] == true) {
        return response.data['data']['phone'] as String?;
      }
    } catch (_) {}
    return null;
  }
}
