import 'package:flutter/foundation.dart';

import '../data/models/painting.dart';
import '../data/services/api_client.dart';
import '../data/services/services.dart';

enum GalleryFilter {
  all('All'),
  oil('Oil'),
  acrylic('Acrylic'),
  watercolor('Watercolor'),
  mixedMedia('Mixed media'),
  available('Available'),
  sold('Sold');

  const GalleryFilter(this.label);
  final String label;

  bool matches(Painting p) {
    switch (this) {
      case GalleryFilter.all:
        return true;
      case GalleryFilter.oil:
        return p.category == PaintingCategory.oil;
      case GalleryFilter.acrylic:
        return p.category == PaintingCategory.acrylic;
      case GalleryFilter.watercolor:
        return p.category == PaintingCategory.watercolor;
      case GalleryFilter.mixedMedia:
        return p.category == PaintingCategory.mixedMedia;
      case GalleryFilter.available:
        return p.isAvailable;
      case GalleryFilter.sold:
        return p.isSold;
    }
  }
}

enum GallerySort {
  newest('Newest'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low');

  const GallerySort(this.label);
  final String label;
}

class GalleryProvider extends ChangeNotifier {
  GalleryProvider(this._service);

  final PaintingService _service;

  List<Painting> _all = const [];
  GalleryFilter _filter = GalleryFilter.all;
  GallerySort _sort = GallerySort.newest;
  String _query = '';
  bool _loading = false;
  bool _loadedOnce = false;
  String? _error;

  GalleryFilter get filter => _filter;
  GallerySort get sort => _sort;
  String get query => _query;
  bool get loading => _loading;
  bool get loadedOnce => _loadedOnce;
  String? get error => _error;
  List<Painting> get all => _all;

  /// Filtered by category/status and the search text, then sorted.
  /// Available works always come before sold ones.
  List<Painting> get visible {
    final q = _query.trim().toLowerCase();
    final list = _all.where((p) {
      if (!_filter.matches(p)) return false;
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) || p.description.toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) {
      if (a.isSold != b.isSold) return a.isSold ? 1 : -1;
      switch (_sort) {
        case GallerySort.priceLowHigh:
          final c = a.price.compareTo(b.price);
          if (c != 0) return c;
          break;
        case GallerySort.priceHighLow:
          final c = b.price.compareTo(a.price);
          if (c != 0) return c;
          break;
        case GallerySort.newest:
          break;
      }
      final ad = a.createdAt ?? DateTime(2000);
      final bd = b.createdAt ?? DateTime(2000);
      return bd.compareTo(ad);
    });
    return list;
  }

  /// The newest available painting, used in the hero banner.
  Painting? get featured {
    final available = _all.where((p) => p.isAvailable).toList();
    if (available.isEmpty) return null;
    available.sort((a, b) => (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000)));
    return available.first;
  }

  void setFilter(GalleryFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void setSort(GallerySort sort) {
    if (_sort == sort) return;
    _sort = sort;
    notifyListeners();
  }

  void setQuery(String query) {
    if (_query == query) return;
    _query = query;
    notifyListeners();
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _service.fetchAll();
      _loadedOnce = true;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Keep a single painting fresh (e.g. after opening its detail page).
  void upsert(Painting painting) {
    final index = _all.indexWhere((p) => p.id == painting.id);
    if (index == -1) {
      _all = [painting, ..._all];
    } else {
      _all = [..._all]..[index] = painting;
    }
    notifyListeners();
  }
}
