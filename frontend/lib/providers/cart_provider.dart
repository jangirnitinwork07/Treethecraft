import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/painting.dart';

/// Originals are one-of-a-kind, so the cart holds each painting at most once.
class CartProvider extends ChangeNotifier {
  CartProvider(this._prefs);

  static const _key = 'cart_items';
  final SharedPreferences _prefs;

  final List<Painting> _items = [];

  List<Painting> get items => List.unmodifiable(_items);
  int get count => _items.length;
  bool get isEmpty => _items.isEmpty;
  int get total => _items.fold(0, (sum, p) => sum + p.price);
  bool contains(String paintingId) => _items.any((p) => p.id == paintingId);

  void restore() {
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      _items
        ..clear()
        ..addAll(list.map((e) => Painting.fromJson((e as Map).cast<String, dynamic>())));
      notifyListeners();
    } catch (_) {
      _prefs.remove(_key);
    }
  }

  /// Returns false if it was already in the cart or is sold.
  bool add(Painting painting) {
    if (painting.isSold || contains(painting.id)) return false;
    _items.add(painting);
    _persist();
    return true;
  }

  void remove(String paintingId) {
    _items.removeWhere((p) => p.id == paintingId);
    _persist();
  }

  void clear() {
    _items.clear();
    _persist();
  }

  void _persist() {
    _prefs.setString(_key, jsonEncode(_items.map((p) => p.toJson()).toList()));
    notifyListeners();
  }
}
