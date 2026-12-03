import '../models/commission.dart';
import '../models/dashboard_stats.dart';
import '../models/order.dart';
import '../models/painting.dart';
import 'api_client.dart';

List<Map<String, dynamic>> _list(dynamic data) =>
    (data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();

Map<String, dynamic> _map(dynamic data) => (data as Map).cast<String, dynamic>();

class AuthService {
  AuthService(this._api);
  final ApiClient _api;

  /// Returns the JWT access token.
  Future<String> login(String username, String password) async {
    final data = _map(await _api.post('/api/auth/login', {
      'username': username,
      'password': password,
    }));
    return data['access_token'] as String;
  }

  /// Validates the current token (throws ApiException 401 if expired).
  Future<void> me() => _api.get('/api/auth/me');
}

class PaintingService {
  PaintingService(this._api);
  final ApiClient _api;

  Future<List<Painting>> fetchAll({String? category, String? status}) async {
    final data = await _api.get('/api/paintings', query: {'category': category, 'status': status});
    return _list(data).map(Painting.fromJson).toList();
  }

  Future<Painting> fetchById(String id) async =>
      Painting.fromJson(_map(await _api.get('/api/paintings/$id')));

  Future<Painting> create(Map<String, dynamic> body) async =>
      Painting.fromJson(_map(await _api.post('/api/paintings', body)));

  Future<Painting> update(String id, Map<String, dynamic> body) async =>
      Painting.fromJson(_map(await _api.put('/api/paintings/$id', body)));

  Future<Painting> setStatus(String id, PaintingStatus status) async => Painting.fromJson(
      _map(await _api.patch('/api/paintings/$id/status', {'status': status.value})));

  Future<void> delete(String id) => _api.delete('/api/paintings/$id');

  /// Admin upload; returns the stored image URL/path.
  Future<String> uploadImage(List<int> bytes, String filename) async {
    final data = _map(await _api.uploadImage('/api/uploads/painting-image', bytes: bytes, filename: filename));
    return data['url'] as String;
  }
}

class OrderService {
  OrderService(this._api);
  final ApiClient _api;

  Future<Order> create(OrderRequest request) async =>
      Order.fromJson(_map(await _api.post('/api/orders', request.toJson())));

  Future<Order> track(String id, String phone) async =>
      Order.fromJson(_map(await _api.get('/api/orders/track/$id', query: {'phone': phone})));

  Future<List<Order>> fetchAll({OrderStatus? status}) async {
    final data = await _api.get('/api/orders', query: {'status': status?.value});
    return _list(data).map(Order.fromJson).toList();
  }

  Future<Order> updateStatus(String id, OrderStatus status) async => Order.fromJson(
      _map(await _api.patch('/api/orders/$id/status', {'status': status.value})));
}

class CommissionService {
  CommissionService(this._api);
  final ApiClient _api;

  Future<String> uploadReference(List<int> bytes, String filename) async {
    final data = _map(await _api.uploadImage('/api/uploads/reference-image', bytes: bytes, filename: filename));
    return data['url'] as String;
  }

  Future<Commission> create(CommissionRequest request) async =>
      Commission.fromJson(_map(await _api.post('/api/commissions', request.toJson())));

  Future<List<Commission>> fetchAll({CommissionStatus? status}) async {
    final data = await _api.get('/api/commissions', query: {'status': status?.value});
    return _list(data).map(Commission.fromJson).toList();
  }

  Future<Commission> updateStatus(String id, CommissionStatus status) async => Commission.fromJson(
      _map(await _api.patch('/api/commissions/$id/status', {'status': status.value})));
}

class AdminService {
  AdminService(this._api);
  final ApiClient _api;

  Future<DashboardStats> stats() async => DashboardStats.fromJson(_map(await _api.get('/api/admin/stats')));
}
