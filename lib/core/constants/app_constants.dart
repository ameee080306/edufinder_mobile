class AppConstants {
  static const String appName = 'EduFinder';
  static const String appVersion = '1.0.0';
  static const String adminWhatsApp = '6281234567890'; // Placeholder

  /// Sanitizes a phone number to international WhatsApp format (e.g. 082287893006 -> 6282287893006)
  static String formatWhatsApp(String? phone) {
    if (phone == null || phone.trim().isEmpty) {
      return adminWhatsApp;
    }
    String clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.startsWith('0')) {
      clean = '62' + clean.substring(1);
    } else if (clean.startsWith('8')) {
      clean = '62' + clean;
    }
    return clean.isEmpty ? adminWhatsApp : clean;
  }
  
  // Animation Durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 400);
  static const Duration animSlow = Duration(milliseconds: 800);
  
  // Asset Paths
  static const String imgPlaceholder = 'assets/images/placeholder.png';
  static const String imgLogo = 'assets/images/logo.png';
  static const String imgEmpty = 'assets/images/empty_state.png';
}
