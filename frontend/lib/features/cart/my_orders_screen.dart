import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:treethecraft/core/widgets/content_width.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/art_image.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../data/models/order.dart';
import '../../providers/order_history_provider.dart';
// (apne folder structure ke hisaab se path check karein)


/// Orders placed from this device/browser.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<OrderHistoryProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<OrderHistoryProvider>();

    Widget content;
    if (history.loading && history.orders.isEmpty) {
      content = const LoadingView();
    } else if (history.error != null && history.orders.isEmpty) {
      content = MessageView.error(history.error!, onRetry: history.load);
    } else if (history.orders.isEmpty) {
      content = MessageView(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Orders you place on this device will show up here.',
        actionLabel: 'Browse the gallery',
        onAction: () => goToGallery(context),
      );
    } else {
      content = Column(children: [for (final o in history.orders) _OrderCard(order: o)]);
    }

    return SiteScaffold(
      body: RefreshIndicator(
        onRefresh: history.load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              ContentWidth(
                maxWidth: 900,
                padVertical: 32,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle(
                      overline: 'Purchases',
                      title: 'My orders',
                      subtitle: 'Track the paintings you have ordered from this device.',
                    ),
                    const SizedBox(height: 28),
                    content,
                  ],
                ),
              ),
              const SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Panel(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Order #${shortId(order.id)}', style: AppText.headline(size: 22)),
                StatusChip.forStatus(order.status.value),
                StatusChip.forStatus(order.paymentStatus, label: order.isPaid ? 'Paid' : 'Payment due'),
              ],
            ),
            const SizedBox(height: 4),
            Text('${formatDateTime(order.createdAt)} · ${order.paymentMethod.label}', style: AppText.label()),
            const SizedBox(height: 14),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(width: 48, height: 58, child: ArtImage(item.imageUrl)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.title, style: AppText.body(size: 14))),
                    Text(formatInr(item.price), style: AppText.body(size: 14)),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                Expanded(child: Text(_statusNote(order.status), style: AppText.label(size: 13))),
                Text(formatInr(order.total), style: AppText.headline(size: 22)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusNote(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'The artist is preparing your painting.';
      case OrderStatus.shipped:
        return 'On its way to you.';
      case OrderStatus.delivered:
        return 'Delivered — enjoy your painting!';
      case OrderStatus.cancelled:
        return 'This order was cancelled.';
    }
  }
}
