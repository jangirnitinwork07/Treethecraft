import 'package:flutter/material.dart';

import '../../data/models/order.dart';
import '../../data/models/painting.dart';
import '../../features/admin/admin_gate.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/cart/checkout_screen.dart';
import '../../features/cart/my_orders_screen.dart';
import '../../features/cart/order_success_screen.dart';
import '../../features/commission/commission_screen.dart';
import '../../features/gallery/home_screen.dart';
import '../../features/painting_detail/painting_detail_screen.dart';
import '../../features/splash/splash_screen.dart';

class Routes {
  Routes._();
  static const splash = '/';
  static const gallery = '/gallery';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orderSuccess = '/order-success';
  static const orders = '/orders';
  static const commission = '/commission';
  static const admin = '/admin';

  static String painting(String id) => '/painting/$id';
}

/// Push a route unless it is already on top.
void navigateTo(BuildContext context, String route, {Object? arguments}) {
  if (ModalRoute.of(context)?.settings.name == route) return;
  if (route == Routes.gallery) {
    goToGallery(context);
    return;
  }
  Navigator.of(context).pushNamed(route, arguments: arguments);
}

/// Back to the gallery, clearing everything above it.
void goToGallery(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil(Routes.gallery, (route) => false);
}

/// Path-based routing so web URLs like /painting/<id> work when opened directly.
class AppRouter {
  AppRouter._();

  static Route<dynamic> generate(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '/');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    Widget page;
    if (segments.isEmpty) {
      page = const SplashScreen();
    } else {
      switch (segments.first) {
        case 'gallery':
          page = const HomeScreen();
          break;
        case 'painting':
          page = segments.length > 1
              ? PaintingDetailScreen(
                  paintingId: segments[1],
                  initial: settings.arguments is Painting ? settings.arguments as Painting : null,
                )
              : const HomeScreen();
          break;
        case 'cart':
          page = const CartScreen();
          break;
        case 'checkout':
          page = const CheckoutScreen();
          break;
        case 'order-success':
          final order = settings.arguments;
          page = order is Order ? OrderSuccessScreen(order: order) : const MyOrdersScreen();
          break;
        case 'orders':
          page = const MyOrdersScreen();
          break;
        case 'commission':
          page = const CommissionScreen();
          break;
        case 'admin':
          page = const AdminGate();
          break;
        default:
          page = const HomeScreen();
      }
    }
    return MaterialPageRoute<dynamic>(builder: (_) => page, settings: settings);
  }

  /// Opening a deep link on web gives one route, not one per path segment.
  static List<Route<dynamic>> initialRoutes(String initialRoute) =>
      [generate(RouteSettings(name: initialRoute))];
}
