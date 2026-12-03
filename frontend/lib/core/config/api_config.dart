import 'package:flutter/foundation.dart';

/// Where the FastAPI backend lives.
///
/// Override at build/run time without editing code:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _stripSlash(_override);
    if (kIsWeb) return 'http://localhost:8000';
    // The Android emulator reaches the host machine at 10.0.2.2.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    // iOS simulator / desktop share the host's localhost.
    return 'http://localhost:8000';
  }

  /// Image URLs are stored as server paths (e.g. /uploads/paintings/x.jpg) so they
  /// keep working if the host changes. Full URLs (e.g. Cloudinary) pass through.
  static String resolveImage(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$baseUrl${path.startsWith('/') ? '' : '/'}$path';
  }

  static String _stripSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
