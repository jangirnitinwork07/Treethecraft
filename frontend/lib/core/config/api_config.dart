

/// Where the FastAPI backend lives.
///
/// Override at build/run time without editing code:
///   flutter run --dart-define=API_BASE_URL=http://localhost:8000
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  // Aapka Live Google Cloud Run Backend URL
  static const String _prodUrl =
      'https://treethecraft-522966777488.europe-west1.run.app';

  /// Artist's WhatsApp number in international format, digits only
  /// (country code + number, no "+", spaces or dashes). Example: 919876543210
  static const String artistWhatsAppNumber = '919521455823';

  /// Public URL of the web app, used in share links.
  static const String siteUrl = 'https://treethecraft-68cc0.web.app';

  /// Link to a painting's detail page on the live site (the web build uses hash URLs).
  static String paintingUrl(String id) => '$siteUrl/#/painting/$id';

  /// wa.me deep link to the artist with a pre-filled message.
  static Uri whatsAppUri(String message) =>
      Uri.parse('https://wa.me/$artistWhatsAppNumber?text=${Uri.encodeComponent(message)}');

  static String get baseUrl {
    if (_override.isNotEmpty) return _stripSlash(_override);
    return _prodUrl;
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
