import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/services/api_client.dart';
import 'data/services/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final api = ApiClient();
  runApp(TreeTheCraftApp(
    prefs: prefs,
    api: api,
    authService: AuthService(api),
    paintingService: PaintingService(api),
    orderService: OrderService(api),
    commissionService: CommissionService(api),
    adminService: AdminService(api),
  ));
}
