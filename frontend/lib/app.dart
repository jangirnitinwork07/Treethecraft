import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/routes.dart';
import 'core/theme/app_theme.dart';
import 'data/services/api_client.dart';
import 'data/services/services.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/gallery_provider.dart';
import 'providers/order_history_provider.dart';

class TreeTheCraftApp extends StatelessWidget {
  const TreeTheCraftApp({
    super.key,
    required this.prefs,
    required this.api,
    required this.authService,
    required this.paintingService,
    required this.orderService,
    required this.commissionService,
    required this.adminService,
  });

  final SharedPreferences prefs;
  final ApiClient api;
  final AuthService authService;
  final PaintingService paintingService;
  final OrderService orderService;
  final CommissionService commissionService;
  final AdminService adminService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services (stateless, data layer)
        Provider<ApiClient>.value(value: api),
        Provider<PaintingService>.value(value: paintingService),
        Provider<OrderService>.value(value: orderService),
        Provider<CommissionService>.value(value: commissionService),

        // State (presentation layer)
        ChangeNotifierProvider(create: (_) => AuthProvider(authService, api, prefs)..restore()),
        ChangeNotifierProvider(create: (_) => GalleryProvider(paintingService)),
        ChangeNotifierProvider(create: (_) => CartProvider(prefs)..restore()),
        ChangeNotifierProvider(create: (_) => OrderHistoryProvider(orderService, prefs)),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(
            paintings: paintingService,
            orders: orderService,
            commissions: commissionService,
            admin: adminService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'TreeTheCraft — Original Paintings',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: Routes.splash,
        onGenerateRoute: AppRouter.generate,
        onGenerateInitialRoutes: AppRouter.initialRoutes,
      ),
    );
  }
}
