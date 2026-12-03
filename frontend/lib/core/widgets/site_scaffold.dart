import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';
import 'responsive.dart';

/// Shared page frame for the buyer side: header with logo + navigation.
class SiteScaffold extends StatelessWidget {
  const SiteScaffold({super.key, required this.body, this.bottomBar});

  final Widget body;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SiteHeader(),
      body: body,
      bottomNavigationBar: bottomBar,
    );
  }
}

class SiteHeader extends StatelessWidget implements PreferredSizeWidget {
  const SiteHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name ?? '';
    final wide = context.screenWidth >= Breakpoints.tablet;
    final canPop = Navigator.of(context).canPop();

    return AppBar(
      toolbarHeight: 68,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      title: ContentWidth(
        child: Row(
          children: [
            if (canPop && !wide)
              IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            const Logo(),
            const Spacer(),
            if (wide) ...[
              _NavLink(label: 'Gallery', route: Routes.gallery, current: current),
              _NavLink(label: 'Commission Art', route: Routes.commission, current: current),
              _NavLink(label: 'My Orders', route: Routes.orders, current: current),
              const SizedBox(width: 8),
            ],
            const CartButton(),
            if (!wide) const _MobileMenu(),
          ],
        ),
      ),
    );
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 26, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? AppColors.cream : AppColors.charcoal;
    return InkWell(
      onTap: () => goToGallery(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.park_outlined, color: AppColors.sage, size: size * 0.95),
            const SizedBox(width: 8),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Tree', style: AppText.headline(size: size).copyWith(color: color)),
                  TextSpan(
                    text: 'The',
                    style: AppText.headline(size: size).copyWith(
                      color: AppColors.terracotta,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  TextSpan(text: 'Craft', style: AppText.headline(size: size).copyWith(color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.route, required this.current});

  final String label;
  final String route;
  final String current;

  @override
  Widget build(BuildContext context) {
    final active = current == route || (route == Routes.gallery && current.startsWith('/painting'));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: active ? null : () => navigateTo(context, route),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.charcoal,
          disabledForegroundColor: AppColors.terracotta,
        ),
        child: Text(label),
      ),
    );
  }
}

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().count;
    return IconButton(
      tooltip: 'Cart',
      onPressed: () => navigateTo(context, Routes.cart),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.terracotta,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}

class _MobileMenu extends StatelessWidget {
  const _MobileMenu();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Menu',
      icon: const Icon(Icons.menu),
      color: AppColors.paper,
      onSelected: (route) => navigateTo(context, route),
      itemBuilder: (context) => const [
        PopupMenuItem(value: Routes.gallery, child: Text('Gallery')),
        PopupMenuItem(value: Routes.commission, child: Text('Commission Art')),
        PopupMenuItem(value: Routes.cart, child: Text('Cart')),
        PopupMenuItem(value: Routes.orders, child: Text('My Orders')),
        PopupMenuDivider(),
        PopupMenuItem(value: Routes.admin, child: Text('Artist login')),
      ],
    );
  }
}

/// Footer shown at the end of long pages.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 64),
      color: AppColors.charcoal,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: ContentWidth(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 16,
          spacing: 24,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Logo(size: 24, onDark: true),
                const SizedBox(height: 6),
                Text(
                  'Original paintings, made by hand. © ${DateTime.now().year}',
                  style: AppText.label(color: const Color(0xFFBDB6AD)),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                _FooterLink('Gallery', () => goToGallery(context)),
                _FooterLink('Commission', () => navigateTo(context, Routes.commission)),
                _FooterLink('My Orders', () => navigateTo(context, Routes.orders)),
                _FooterLink('Artist login', () => navigateTo(context, Routes.admin)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: AppColors.cream),
        child: Text(label),
      );
}
