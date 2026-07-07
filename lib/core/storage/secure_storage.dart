import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  static final SecureStorage _instance = SecureStorage._internal();
  factory SecureStorage() => _instance;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  
  static const String _keyToken = 'auth_token';
  static const String _keyUser = 'cached_user';
  static const String _keyIsFirstLaunch = 'is_first_launch';

  SecureStorage._internal();

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _keyToken, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: _keyToken);
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _keyToken);
  }

  Future<void> saveUser(String userJson) async {
    await _secureStorage.write(key: _keyUser, value: userJson);
  }

  Future<String?> getUser() async {
    return await _secureStorage.read(key: _keyUser);
  }

  Future<void> deleteUser() async {
    await _secureStorage.delete(key: _keyUser);
  }

  Future<void> deleteAll() async {
    await _secureStorage.deleteAll();
  }

  // Handle migration from SharedPreferences to SecureStorage if needed
  Future<void> migrateFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    if (token != null) {
      await saveToken(token);
      await prefs.remove(_keyToken);
    }
  }

  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirst = prefs.getBool(_keyIsFirstLaunch) ?? true;
    if (isFirst) {
      await prefs.setBool(_keyIsFirstLaunch, false);
    }
    return isFirst;
  }
}
