import 'package:flutter/foundation.dart';

import '../data/models/commission.dart';
import '../data/models/dashboard_stats.dart';
import '../data/models/order.dart';
import '../data/models/painting.dart';
import '../data/services/api_client.dart';
import '../data/services/services.dart';

/// State for the artist's admin panel. Mutating methods throw [ApiException]
/// so screens can show the message in a SnackBar.
class AdminProvider extends ChangeNotifier {
  AdminProvider({
    required PaintingService paintings,
    required OrderService orders,
    required CommissionService commissions,
    required AdminService admin,
  })  : _paintingService = paintings,
        _orderService = orders,
        _commissionService = commissions,
        _adminService = admin;

  final PaintingService _paintingService;
  final OrderService _orderService;
  final CommissionService _commissionService;
  final AdminService _adminService;

  DashboardStats? stats;
  List<Painting> paintings = const [];
  List<Order> orders = const [];
  List<Commission> commissions = const [];

  bool loadingStats = false;
  bool loadingPaintings = false;
  bool loadingOrders = false;
  bool loadingCommissions = false;
  String? error;

  Future<void> _guard(void Function(bool) setLoading, Future<void> Function() body) async {
    setLoading(true);
    error = null;
    notifyListeners();
    try {
      await body();
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadStats() => _guard((v) => loadingStats = v, () async {
        stats = await _adminService.stats();
      });

  Future<void> loadPaintings() => _guard((v) => loadingPaintings = v, () async {
        paintings = await _paintingService.fetchAll();
      });

  Future<void> loadOrders() => _guard((v) => loadingOrders = v, () async {
        orders = await _orderService.fetchAll();
      });

  Future<void> loadCommissions() => _guard((v) => loadingCommissions = v, () async {
        commissions = await _commissionService.fetchAll();
      });

  Future<void> loadAll() => Future.wait([loadStats(), loadPaintings(), loadOrders(), loadCommissions()]);

  // ---------------------------------------------------------------- paintings
  Future<String> uploadPaintingImage(List<int> bytes, String filename) =>
      _paintingService.uploadImage(bytes, filename);

  Future<Painting> savePainting({String? id, required Map<String, dynamic> body}) async {
    final saved = id == null
        ? await _paintingService.create(body)
        : await _paintingService.update(id, body);
    _replacePainting(saved);
    loadStats();
    return saved;
  }

  Future<void> setPaintingStatus(Painting painting, PaintingStatus status) async {
    final saved = await _paintingService.setStatus(painting.id, status);
    _replacePainting(saved);
    loadStats();
  }

  Future<void> deletePainting(String id) async {
    await _paintingService.delete(id);
    paintings = paintings.where((p) => p.id != id).toList();
    notifyListeners();
    loadStats();
  }

  void _replacePainting(Painting saved) {
    final i = paintings.indexWhere((p) => p.id == saved.id);
    paintings = i == -1 ? [saved, ...paintings] : ([...paintings]..[i] = saved);
    notifyListeners();
  }

  // ---------------------------------------------------------------- orders
  Future<void> updateOrderStatus(Order order, OrderStatus status) async {
    final saved = await _orderService.updateStatus(order.id, status);
    orders = orders.map((o) => o.id == saved.id ? saved : o).toList();
    notifyListeners();
    // Cancelling releases paintings, so refresh those numbers too.
    loadStats();
    if (status == OrderStatus.cancelled) loadPaintings();
  }

  // ---------------------------------------------------------------- commissions
  Future<void> updateCommissionStatus(Commission commission, CommissionStatus status) async {
    final saved = await _commissionService.updateStatus(commission.id, status);
    commissions = commissions.map((c) => c.id == saved.id ? saved : c).toList();
    notifyListeners();
    loadStats();
  }

  /// Forget everything on logout.
  void reset() {
    stats = null;
    paintings = const [];
    orders = const [];
    commissions = const [];
    error = null;
    notifyListeners();
  }
}
