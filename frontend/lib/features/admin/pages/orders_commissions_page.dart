import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/art_image.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/responsive.dart';
import '../../../data/models/commission.dart';
import '../../../data/models/order.dart';
import '../../../data/services/api_client.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/gallery_provider.dart';

class OrdersCommissionsPage extends StatelessWidget {
  const OrdersCommissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final newCommissions = admin.commissions.where((c) => c.status == CommissionStatus.newRequest).length;
    final pendingOrders = admin.orders.where((o) => o.status == OrderStatus.pending).length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: Column(
          children: [
            Container(
              color: AppColors.cream,
              padding: EdgeInsets.fromLTRB(pagePadding(context.screenWidth), 20, pagePadding(context.screenWidth), 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!context.isMobile) const SectionTitle(overline: 'Studio', title: 'Orders & commissions'),
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: AppColors.charcoal,
                    unselectedLabelColor: AppColors.muted,
                    indicatorColor: AppColors.terracotta,
                    dividerColor: AppColors.border,
                    tabs: [
                      Tab(text: pendingOrders > 0 ? 'Orders ($pendingOrders pending)' : 'Orders'),
                      Tab(text: newCommissions > 0 ? 'Commissions ($newCommissions new)' : 'Commissions'),
                    ],
                  ),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(children: [_OrdersTab(), _CommissionsTab()]),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================================= Orders
class _OrdersTab extends StatefulWidget {
  const _OrdersTab();

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final orders = admin.orders.where((o) => _filter == null || o.status == _filter).toList();
    final pad = pagePadding(context.screenWidth);

    return RefreshIndicator(
      onRefresh: admin.loadOrders,
      child: ListView(
        padding: EdgeInsets.fromLTRB(pad, 16, pad, 40),
        children: [
          _FilterChips<OrderStatus>(
            values: OrderStatus.values,
            selected: _filter,
            label: (s) => s.label,
            onSelected: (s) => setState(() => _filter = s),
          ),
          const SizedBox(height: 16),
          if (admin.loadingOrders && admin.orders.isEmpty)
            const LoadingView()
          else if (orders.isEmpty)
            const MessageView(icon: Icons.inventory_2_outlined, title: 'No orders here')
          else
            for (final o in orders) _OrderTile(key: ValueKey(o.id), order: o),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({super.key, required this.order});

  final Order order;

  Future<void> _changeStatus(BuildContext context, OrderStatus status) async {
    if (status == order.status) return;
    if (status == OrderStatus.cancelled) {
      final ok = await confirmDialog(
        context,
        title: 'Cancel this order?',
        message: 'The paintings in it will be marked available again. This can\'t be undone.',
        confirmLabel: 'Cancel order',
        destructive: true,
      );
      if (!ok || !context.mounted) return;
    }
    try {
      await context.read<AdminProvider>().updateOrderStatus(order, status);
      if (!context.mounted) return;
      if (status == OrderStatus.cancelled) context.read<GalleryProvider>().refresh();
      showMessage(context, 'Order #${shortId(order.id)} → ${status.label}');
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('#${shortId(o.id)}', style: AppText.headline(size: 20)),
                Text(o.buyerName, style: AppText.body(size: 15).copyWith(fontWeight: FontWeight.w600)),
                StatusChip.forStatus(o.status.value),
                StatusChip.forStatus(o.paymentStatus, label: o.isPaid ? 'Paid' : 'Unpaid'),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${formatInr(o.total)} · ${o.items.length} painting${o.items.length == 1 ? '' : 's'} · ${formatDateTime(o.createdAt)}',
                style: AppText.label(size: 12.5),
              ),
            ),
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 640;
                  final buyer = _InfoBlock(
                    title: 'Buyer & shipping',
                    lines: [
                      o.buyerName,
                      o.phone,
                      o.email,
                      '',
                      o.address.multiline,
                      if (o.notes != null && o.notes!.isNotEmpty) '\nNote: ${o.notes}',
                    ],
                    copyText: '${o.buyerName}\n${o.phone}\n${o.address.multiline}',
                  );
                  final payment = _InfoBlock(
                    title: 'Payment',
                    lines: [
                      o.paymentMethod.label,
                      o.isPaid ? 'Paid' : 'Not yet paid',
                      if (o.paymentReference != null) 'Ref: ${o.paymentReference}',
                    ],
                  );
                  return wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Expanded(child: buyer), const SizedBox(width: 24), Expanded(child: payment)],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [buyer, const SizedBox(height: 16), payment],
                        );
                },
              ),
              const SizedBox(height: 16),
              Text('ITEMS', style: AppText.overline(color: AppColors.muted)),
              const SizedBox(height: 8),
              for (final item in o.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => showZoomableImage(context, item.imageUrl, title: item.title),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: SizedBox(width: 44, height: 54, child: ArtImage(item.imageUrl)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text('${item.title} · ${item.dimensions}', style: AppText.body(size: 14))),
                      Text(formatInr(item.price), style: AppText.body(size: 14)),
                    ],
                  ),
                ),
              const Divider(height: 28),
              Text('ORDER STATUS', style: AppText.overline(color: AppColors.muted)),
              const SizedBox(height: 8),
              if (o.status == OrderStatus.cancelled)
                Text('Cancelled — the paintings were released back to the gallery.', style: AppText.label())
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<OrderStatus>(
                    showSelectedIcon: false,
                    segments: [
                      for (final s in OrderStatus.values) ButtonSegment(value: s, label: Text(s.label)),
                    ],
                    selected: {o.status},
                    onSelectionChanged: (set) => _changeStatus(context, set.first),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================================= Commissions
class _CommissionsTab extends StatefulWidget {
  const _CommissionsTab();

  @override
  State<_CommissionsTab> createState() => _CommissionsTabState();
}

class _CommissionsTabState extends State<_CommissionsTab> {
  CommissionStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final list = admin.commissions.where((c) => _filter == null || c.status == _filter).toList();
    final pad = pagePadding(context.screenWidth);

    return RefreshIndicator(
      onRefresh: admin.loadCommissions,
      child: ListView(
        padding: EdgeInsets.fromLTRB(pad, 16, pad, 40),
        children: [
          _FilterChips<CommissionStatus>(
            values: CommissionStatus.values,
            selected: _filter,
            label: (s) => s.label,
            onSelected: (s) => setState(() => _filter = s),
          ),
          const SizedBox(height: 16),
          if (admin.loadingCommissions && admin.commissions.isEmpty)
            const LoadingView()
          else if (list.isEmpty)
            const MessageView(icon: Icons.brush_outlined, title: 'No commission requests here')
          else
            for (final c in list) _CommissionTile(key: ValueKey(c.id), commission: c),
        ],
      ),
    );
  }
}

class _CommissionTile extends StatelessWidget {
  const _CommissionTile({super.key, required this.commission});

  final Commission commission;

  Future<void> _changeStatus(BuildContext context, CommissionStatus status) async {
    if (status == commission.status) return;
    try {
      await context.read<AdminProvider>().updateCommissionStatus(commission, status);
      if (context.mounted) showMessage(context, 'Commission from ${commission.name} → ${status.label}');
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = commission;
    final hasRef = c.referenceImageUrl != null && c.referenceImageUrl!.isNotEmpty;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(c.name, style: AppText.headline(size: 22)),
            StatusChip.forStatus(c.status.value, label: c.status.label),
          ],
        ),
        const SizedBox(height: 2),
        Text('Received ${formatDateTime(c.createdAt)}', style: AppText.label(size: 12.5)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(Icons.straighten, c.size),
            _Tag(Icons.palette_outlined, c.medium),
            _Tag(Icons.currency_rupee, c.budgetRange),
          ],
        ),
        const SizedBox(height: 12),
        Text(c.description, style: AppText.body(size: 14.5)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            if (c.email != null) _Contact(icon: Icons.mail_outline, value: c.email!),
            if (c.whatsapp != null) _Contact(icon: Icons.chat_outlined, value: c.whatsapp!),
          ],
        ),
        const Divider(height: 28),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<CommissionStatus>(
            showSelectedIcon: false,
            segments: [
              for (final s in CommissionStatus.values) ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {c.status},
            onSelectionChanged: (set) => _changeStatus(context, set.first),
          ),
        ),
      ],
    );

    final reference = hasRef
        ? InkWell(
            onTap: () => showZoomableImage(context, c.referenceImageUrl, title: 'Reference from ${c.name}'),
            borderRadius: BorderRadius.circular(8),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(width: 150, height: 150, child: ArtImage(c.referenceImageUrl)),
                ),
                const SizedBox(height: 6),
                Text('Reference · tap to zoom', style: AppText.label(size: 11.5)),
              ],
            ),
          )
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (reference == null) return details;
            if (constraints.maxWidth >= 600) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Expanded(child: details), const SizedBox(width: 20), reference],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [reference, const SizedBox(height: 16), details],
            );
          },
        ),
      ),
    );
  }
}

// ======================================================================= shared bits
class _FilterChips<T> extends StatelessWidget {
  const _FilterChips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget chip(String text, bool isSelected, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(text),
            selected: isSelected,
            onSelected: (_) => onTap(),
            labelStyle: AppText.label(color: isSelected ? AppColors.cream : AppColors.charcoal),
            selectedColor: AppColors.charcoal,
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('All', selected == null, () => onSelected(null)),
          for (final v in values) chip(label(v), selected == v, () => onSelected(v)),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.title, required this.lines, this.copyText});

  final String title;
  final List<String> lines;
  final String? copyText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title.toUpperCase(), style: AppText.overline(color: AppColors.muted)),
            if (copyText != null)
              IconButton(
                tooltip: 'Copy address',
                visualDensity: VisualDensity.compact,
                iconSize: 16,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: copyText!));
                  showMessage(context, 'Shipping details copied');
                },
                icon: const Icon(Icons.copy_outlined),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SelectableText(lines.join('\n'), style: AppText.body(size: 14)),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.linen, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.muted),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: AppText.label(size: 12.5, color: AppColors.charcoal))),
        ],
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.icon, required this.value});
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.terracotta),
        const SizedBox(width: 6),
        Flexible(child: SelectableText(value, style: AppText.body(size: 14))),
      ],
    );
  }
}
