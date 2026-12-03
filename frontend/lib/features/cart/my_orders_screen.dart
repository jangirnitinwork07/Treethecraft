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
import '../../data/services/api_client.dart';
import '../../providers/order_history_provider.dart';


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
        message: 'Orders you place on this device will show up here. '
            'Ordered from another device? Track it above with your order ID and phone.',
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
                    const _TrackOrderBox(),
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

/// Lets buyers who switched browser/device find an order by ID + phone.
class _TrackOrderBox extends StatefulWidget {
  const _TrackOrderBox();

  @override
  State<_TrackOrderBox> createState() => _TrackOrderBoxState();
}

class _TrackOrderBoxState extends State<_TrackOrderBox> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final order = await context.read<OrderHistoryProvider>().lookup(_id.text, _phone.text);
      if (!mounted) return;
      _id.clear();
      _phone.clear();
      showMessage(context, 'Found order #${shortId(order.id)} — ${order.status.label}');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.statusCode == 404
          ? 'No order matches that ID and phone number. Please check both and try again.'
          : e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final idField = TextFormField(
      controller: _id,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Order ID or reference',
        hintText: 'e.g. #A1B2C3D4',
        isDense: true,
      ),
      validator: (v) {
        final t = (v ?? '').trim().replaceAll('#', '');
        if (t.length < 6) return 'Enter your order ID';
        if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(t)) return 'Use the ID from your confirmation';
        return null;
      },
    );
    final phoneField = TextFormField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.search,
      onFieldSubmitted: (_) => _submit(),
      decoration: const InputDecoration(
        labelText: 'Phone used at checkout',
        isDense: true,
      ),
      validator: (v) {
        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
        return digits.length < 10 ? 'Enter a valid phone number' : null;
      },
    );
    final button = FilledButton.icon(
      onPressed: _busy ? null : _submit,
      icon: _busy
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.search, size: 18),
      label: const Text('Track'),
    );

    return Panel(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Track an order', style: AppText.headline(size: 22)),
            const SizedBox(height: 4),
            Text(
              'Placed an order on another phone or browser? Enter its ID and your phone number.',
              style: AppText.label(),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) {
                if (c.maxWidth < 560) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [idField, const SizedBox(height: 12), phoneField, const SizedBox(height: 12), button],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: idField),
                    const SizedBox(width: 12),
                    Expanded(child: phoneField),
                    const SizedBox(width: 12),
                    Padding(padding: const EdgeInsets.only(top: 2), child: button),
                  ],
                );
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: AppText.label(color: AppColors.error)),
            ],
          ],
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
