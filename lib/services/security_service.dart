import 'package:flutter/services.dart';

class SecurityService {
  static const _channel = MethodChannel('com.example.edufinder/security');

  /// Toggles screenshot and screen recording protection (Android only)
  static Future<void> toggleScreenshotProtection(bool enabled) async {
    try {
      await _channel.invokeMethod('toggleScreenshotProtection', {'enabled': enabled});
    } catch (_) {}
  }

  /// Detects if the device has root access (Android only)
  static Future<bool> isRooted() async {
    try {
      final bool rooted = await _channel.invokeMethod('isRooted');
      return rooted;
    } catch (_) {
      return false;
    }
  }

  /// Detects if the app is running on an emulator (Android only)
  static Future<bool> isEmulator() async {
    try {
      final bool emulator = await _channel.invokeMethod('isEmulator');
      return emulator;
    } catch (_) {
      return false;
    }
  }
}
