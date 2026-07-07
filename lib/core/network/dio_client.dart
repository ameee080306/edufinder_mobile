import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/api_config.dart';
import '../storage/secure_storage.dart';
import 'navigation_service.dart';
import 'package:flutter/foundation.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late Dio _dio;
  final SecureStorage _storage = SecureStorage();

  DioClient._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          
          if (kDebugMode) {
            print('🌐 [REQUEST] ${options.method} ${options.uri}');
            if (options.data != null) {
              dynamic loggedData = options.data;
              if (loggedData is Map) {
                final scrubbed = Map.from(loggedData);
                if (scrubbed.containsKey('password')) scrubbed['password'] = '******';
                if (scrubbed.containsKey('token')) scrubbed['token'] = '******';
                loggedData = scrubbed;
              } else if (loggedData is FormData) {
                final fields = loggedData.fields.map((f) => '${f.key}: ${f.key == 'password' ? '******' : f.value}').toList();
                loggedData = 'FormData: $fields';
              }
              print('📦 [BODY] $loggedData');
            }
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print('✅ [RESPONSE] [${response.statusCode}] ${response.requestOptions.uri}');
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          if (kDebugMode) {
            print('❌ [ERROR] [${e.response?.statusCode}] ${e.requestOptions.uri}');
            if (e.response?.data != null) {
              dynamic errorData = e.response?.data;
              if (errorData is Map) {
                final scrubbed = Map.from(errorData);
                if (scrubbed.containsKey('password')) scrubbed['password'] = '******';
                if (scrubbed.containsKey('token')) scrubbed['token'] = '******';
                errorData = scrubbed;
              }
              print('⚠️ [ERROR DATA] $errorData');
            }
          }
          
          if (e.response?.statusCode == 401) {
            // Securely wipe auth data locally
            final storage = SecureStorage();
            await storage.deleteToken();
            await storage.deleteUser();
            
            // Fire navigation callback
            NavigationService.onUnauthorized?.call();
          }
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;

  String? _parseErrorMessage(DioException e) {
    if (e.response != null && e.response?.data != null) {
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['message'] != null) {
        return data['message'].toString();
      }
    }
    
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi timeout. Periksa internet Anda.';
      case DioExceptionType.connectionError:
        return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
      default:
        return 'Terjadi kesalahan tidak terduga.';
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw Exception(_parseErrorMessage(e));
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw Exception(_parseErrorMessage(e));
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw Exception(_parseErrorMessage(e));
    }
  }

  Future<Response> delete(String path, {dynamic data}) async {
    try {
      return await _dio.delete(path, data: data);
    } on DioException catch (e) {
      throw Exception(_parseErrorMessage(e));
    }
  }
}
