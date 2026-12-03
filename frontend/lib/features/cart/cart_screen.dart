import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/art_image.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../data/models/painting.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return SiteScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContentWidth(
              padVertical: 32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(child: SectionTitle(overline: 'Your selection', title: 'Cart')),
                      TextButton.icon(
                        onPressed: () => navigateTo(context, Routes.orders),
                        icon: const Icon(Icons.receipt_long_outlined, size: 18),
                        label: const Text('My orders'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  if (cart.isEmpty)
                    MessageView(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Your cart is empty',
                      message: 'Find a painting you love in the gallery.',
                      actionLabel: 'Browse the gallery',
                      onAction: () => goToGallery(context),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= Breakpoints.tablet;
                        final list = Column(
                          children: [
                            for (final p in cart.items) _CartRow(painting: p, onRemove: () => cart.remove(p.id)),
                          ],
                        );
                        final summary = _Summary(total: cart.total, count: cart.count);
                        if (wide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: list),
                              const SizedBox(width: 40),
                              SizedBox(width: 360, child: summary),
                            ],
                          );
                        }
                        return Column(children: [list, const SizedBox(height: 24), summary]);
                      },
                    ),
                ],
              ),
            ),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.painting, required this.onRemove});

  final Painting painting;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final size = context.isMobile ? 84.0 : 110.0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pushNamed(Routes.painting(painting.id), arguments: painting),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(width: size, height: size * 1.2, child: ArtImage(painting.imageUrl)),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(painting.title, style: AppText.headline(size: 22)),
                const SizedBox(height: 4),
                Text('${painting.category.label} · ${painting.dimensions}', style: AppText.label()),
                const SizedBox(height: 8),
                Text(
                  formatInr(painting.price),
                  style: AppText.label(size: 15, color: AppColors.terracotta).copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.total, required this.count});

  final int total;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order summary', style: AppText.headline(size: 24)),
          const SizedBox(height: 18),
          _line('Paintings ($count)', formatInr(total)),
          _line('Shipping', 'Free'),
          const Divider(height: 28),
          _line('Total', formatInr(total), bold: true),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pushNamed(Routes.checkout),
              child: const Text('Proceed to checkout'),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(onPressed: () => goToGallery(context), child: const Text('Continue browsing')),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppText.body(size: bold ? 16 : 15))),
            Text(
              value,
              style: AppText.body(size: bold ? 18 : 15).copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
            ),
          ],
        ),
      );
}
