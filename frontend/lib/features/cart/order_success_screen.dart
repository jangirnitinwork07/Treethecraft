import 'package:flutter/material.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/contact.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../data/models/order.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final firstName = order.buyerName.split(' ').first;
    return SiteScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContentWidth(
              maxWidth: 680,
              padVertical: 48,
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(color: AppColors.sageSoft, shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: AppColors.sage, size: 36),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Thank you, $firstName!',
                    textAlign: TextAlign.center,
                    style: AppText.headline(size: context.isMobile ? 34 : 44),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your order is placed. The artist will confirm and share shipping '
                    'updates at ${order.email}.',
                    textAlign: TextAlign.center,
                    style: AppText.body(color: AppColors.muted),
                  ),
                  const SizedBox(height: 32),
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _row('Order reference', '#${shortId(order.id)}', selectable: true),
                        _row('Order ID', order.id, selectable: true),
                        _row('Placed on', formatDateTime(order.createdAt)),
                        _row('Payment', '${order.paymentMethod.label} · ${order.isPaid ? 'Paid' : 'Pay on delivery'}'),
                        if (order.paymentReference != null) _row('Payment ref.', order.paymentReference!),
                        const Divider(height: 28),
                        for (final item in order.items) _row(item.title, formatInr(item.price)),
                        const Divider(height: 28),
                        _row('Total', formatInr(order.total), bold: true),
                        const SizedBox(height: 12),
                        Text('Shipping to', style: AppText.label()),
                        const SizedBox(height: 4),
                        Text('${order.buyerName}\n${order.address.multiline}', style: AppText.body(size: 14)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sage,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => openArtistWhatsApp(context, orderDetailsMessage(order)),
                      icon: const Icon(Icons.chat_outlined, size: 18),
                      label: const Text('Send Order Details on WhatsApp'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Optional — lets the artist know right away.',
                    textAlign: TextAlign.center,
                    style: AppText.label(size: 12),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton(onPressed: () => goToGallery(context), child: const Text('Continue browsing')),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pushNamed(Routes.orders),
                        child: const Text('View my orders'),
                      ),
                    ],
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

  Widget _row(String label, String value, {bool bold = false, bool selectable = false}) {
    final style = AppText.body(size: bold ? 16 : 14).copyWith(fontWeight: bold ? FontWeight.w700 : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: AppText.label(size: 14))),
          const SizedBox(width: 12),
          Flexible(
            child: selectable
                ? SelectableText(value, textAlign: TextAlign.right, style: style)
                : Text(value, textAlign: TextAlign.right, style: style),
          ),
        ],
      ),
    );
  }
}
