import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import 'pages/dashboard_page.dart';
import 'pages/manage_paintings_page.dart';
import 'pages/orders_commissions_page.dart';

/// Admin layout: NavigationRail on wide screens, bottom NavigationBar on phones.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _destinations = [
    (Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
    (Icons.palette_outlined, Icons.palette, 'Paintings'),
    (Icons.inventory_2_outlined, Icons.inventory_2, 'Orders'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AdminProvider>().loadAll());
  }

  Future<void> _logout() async {
    final ok = await confirmDialog(context, title: 'Log out?', message: 'You will need to log in again.', confirmLabel: 'Log out');
    if (!ok || !mounted) return;
    context.read<AdminProvider>().reset();
    await context.read<AuthProvider>().logout();
  }

  void _go(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(onNavigate: _go),
      const ManagePaintingsPage(),
      const OrdersCommissionsPage(),
    ];
    final wide = context.screenWidth >= Breakpoints.tablet;
    final page = IndexedStack(index: _index, children: pages);

    if (wide) {
      final extended = context.screenWidth >= Breakpoints.desktop;
      return Scaffold(
        body: Row(
          children: [
            Container(
              color: AppColors.paper,
              child: Column(
                children: [
                  Expanded(
                    child: NavigationRail(
                      extended: extended,
                      minExtendedWidth: 220,
                      backgroundColor: AppColors.paper,
                      selectedIndex: _index,
                      onDestinationSelected: _go,
                      indicatorColor: AppColors.terracottaSoft,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: extended
                            ? const Logo(size: 22)
                            : const Icon(Icons.park_outlined, color: AppColors.sage, size: 28),
                      ),
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'View shop',
                    onPressed: () => goToGallery(context),
                    icon: const Icon(Icons.storefront_outlined),
                  ),
                  IconButton(
                    tooltip: 'Log out',
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: page),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_destinations[_index].$3),
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        actions: [
          IconButton(tooltip: 'View shop', onPressed: () => goToGallery(context), icon: const Icon(Icons.storefront_outlined)),
          IconButton(tooltip: 'Log out', onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        backgroundColor: AppColors.paper,
        indicatorColor: AppColors.terracottaSoft,
        destinations: [
          for (final d in _destinations)
            NavigationDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: d.$3),
        ],
      ),
    );
  }
}
