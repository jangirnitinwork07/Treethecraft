import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/order.dart';
import '../data/services/api_client.dart';
import '../data/services/services.dart';

/// Buyers don't have accounts, so the orders placed on this device are
/// remembered locally (id + phone) and fetched fresh from the server.
class OrderHistoryProvider extends ChangeNotifier {
  OrderHistoryProvider(this._service, this._prefs);

  static const _key = 'my_orders';
  final OrderService _service;
  final SharedPreferences _prefs;

  List<Order> _orders = const [];
  bool _loading = false;
  String? _error;

  List<Order> get orders => _orders;
  bool get loading => _loading;
  String? get error => _error;

  List<Map<String, String>> get _refs {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => (e as Map).map((k, v) => MapEntry(k.toString(), v.toString())))
          .toList();
    } catch (_) {
      return [];
    }
  }

  bool get hasOrders => _refs.isNotEmpty;

  Future<void> remember(Order order) async {
    final refs = _refs..insert(0, {'id': order.id, 'phone': order.phone});
    await _prefs.setString(_key, jsonEncode(refs));
    _orders = [order, ..._orders.where((o) => o.id != order.id)];
    notifyListeners();
  }

  Future<void> load() async {
    final refs = _refs;
    _loading = true;
    _error = null;
    notifyListeners();
    final results = <Order>[];
    try {
      for (final ref in refs) {
        try {
          results.add(await _service.track(ref['id']!, ref['phone']!));
        } on ApiException catch (e) {
          if (e.statusCode != 404) rethrow; // skip orders that no longer exist
        }
      }
      _orders = results;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
