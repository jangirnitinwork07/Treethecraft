import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/services/api_client.dart';
import '../data/services/services.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service, this._api, this._prefs) {
    _api.onUnauthorized = _handleUnauthorized;
  }

  static const _tokenKey = 'admin_token';

  final AuthService _service;
  final ApiClient _api;
  final SharedPreferences _prefs;

  String? _token;
  bool _initialized = false;
  bool _loading = false;
  String? _error;

  bool get isLoggedIn => _token != null;
  bool get initialized => _initialized;
  bool get loading => _loading;
  String? get error => _error;

  /// Restores a saved session and checks it is still valid.
  Future<void> restore() async {
    final saved = _prefs.getString(_tokenKey);
    if (saved != null) {
      _token = saved;
      _api.token = saved;
      try {
        await _service.me();
      } on ApiException catch (e) {
        if (e.isUnauthorized) {
          await _clear();
        }
        // Network errors: keep the token, the next call will tell.
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final token = await _service.login(username.trim(), password);
      _token = token;
      _api.token = token;
      await _prefs.setString(_tokenKey, token);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _clear();
    notifyListeners();
  }

  Future<void> _clear() async {
    _token = null;
    _api.token = null;
    await _prefs.remove(_tokenKey);
  }

  void _handleUnauthorized() {
    if (_token == null) return;
    _error = 'Your session expired. Please log in again.';
    logout();
  }
}
