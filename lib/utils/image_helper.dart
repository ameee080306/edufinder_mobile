import '../config/api_config.dart';

class ImageHelper {
  /// Mengonversi path gambar relatif atau absolut dari Laravel menjadi URL penuh yang dapat diakses.
  /// Mengganti 127.0.0.1 atau localhost dengan host dari ApiConfig.baseUrl secara dinamis
  /// untuk memastikan gambar ter-load dengan benar di perangkat fisik maupun emulator.
  static String getFullImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';

    // Ekstrak base URL utama sebelum /api (contoh: http://192.168.95.97/edufinder/public)
    String basePath;
    try {
      if (ApiConfig.baseUrl.endsWith('/api')) {
        basePath = ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 4);
      } else {
        basePath = ApiConfig.baseUrl;
      }
    } catch (_) {
      basePath = 'http://10.0.2.2:8000'; // Fallback aman
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      try {
        final uriPath = Uri.parse(path);
        final uriBase = Uri.parse(basePath);
        
        final newUri = uriPath.replace(
          scheme: uriBase.scheme,
          host: uriBase.host,
          port: uriBase.port,
        );
        return newUri.toString();
      } catch (_) {
        return path;
      }
    }

    // Penanganan path relatif
    String cleanPath = path;
    if (cleanPath.startsWith('storage/')) {
      cleanPath = cleanPath.substring('storage/'.length);
    }
    if (cleanPath.startsWith('/')) {
      cleanPath = cleanPath.substring(1);
    }

    return '$basePath/storage/$cleanPath';
  }
}
