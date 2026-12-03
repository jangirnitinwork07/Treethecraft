import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/responsive.dart';
import '../../../providers/admin_provider.dart';
import '../painting_form_screen.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onNavigate});

  /// Switch admin tab: 1 = Paintings, 2 = Orders & Commissions.
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final stats = admin.stats;

    return RefreshIndicator(
      onRefresh: admin.loadAll,
      child: ListView(
        padding: EdgeInsets.all(pagePadding(context.screenWidth)),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            spacing: 12,
            children: [
              const SectionTitle(overline: 'Studio', title: 'Overview'),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: admin.loadAll,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Refresh'),
                  ),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<bool>(builder: (_) => const PaintingFormScreen()),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add painting'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          if (admin.error != null && stats == null)
            MessageView.error(admin.error!, onRetry: admin.loadAll)
          else if (stats == null)
            const LoadingView()
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1000
                    ? 4
                    : constraints.maxWidth >= 560
                        ? 3
                        : 2;
                const gap = 14.0;
                final w = (constraints.maxWidth - gap * (columns - 1)) / columns;
                final cards = [
                  _StatCard('Total paintings', '${stats.totalPaintings}', Icons.palette_outlined, AppColors.charcoal, onTap: () => onNavigate(1)),
                  _StatCard('Available', '${stats.availablePaintings}', Icons.check_circle_outline, AppColors.sage, onTap: () => onNavigate(1)),
                  _StatCard('Sold', '${stats.soldPaintings}', Icons.sell_outlined, AppColors.terracotta, onTap: () => onNavigate(1)),
                  _StatCard('Pending commissions', '${stats.pendingCommissions}', Icons.brush_outlined, AppColors.ochre,
                      badge: stats.newCommissions > 0 ? '${stats.newCommissions} new' : null, onTap: () => onNavigate(2)),
                  _StatCard('Total orders', '${stats.totalOrders}', Icons.inventory_2_outlined, AppColors.charcoal,
                      badge: stats.pendingOrders > 0 ? '${stats.pendingOrders} to ship' : null, onTap: () => onNavigate(2)),
                  _StatCard('Revenue', formatInr(stats.revenue), Icons.currency_rupee, AppColors.sage, onTap: () => onNavigate(2)),
                ];
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [for (final c in cards) SizedBox(width: w, child: c)],
                );
              },
            ),
            const SizedBox(height: 32),
            Text('Latest orders', style: AppText.headline(size: 24)),
            const SizedBox(height: 12),
            if (admin.orders.isEmpty)
              Text('No orders yet.', style: AppText.body(color: AppColors.muted))
            else
              Panel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final o in admin.orders.take(5))
                      ListTile(
                        onTap: () => onNavigate(2),
                        title: Text('${o.buyerName} · #${shortId(o.id)}'),
                        subtitle: Text('${o.items.map((i) => i.title).join(', ')}\n${formatDateTime(o.createdAt)}'),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatInr(o.total), style: AppText.body(size: 14).copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            StatusChip.forStatus(o.status.value),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 32),
            Text('Latest commission requests', style: AppText.headline(size: 24)),
            const SizedBox(height: 12),
            if (admin.commissions.isEmpty)
              Text('No commission requests yet.', style: AppText.body(color: AppColors.muted))
            else
              Panel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final c in admin.commissions.take(5))
                      ListTile(
                        onTap: () => onNavigate(2),
                        title: Text('${c.name} · ${c.medium}'),
                        subtitle: Text('${c.size} · ${c.budgetRange}', maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: StatusChip.forStatus(c.status.value, label: c.status.label),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.icon, this.color, {this.badge, this.onTap});

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 22),
                  const Spacer(),
                  if (badge != null)
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.terracottaSoft, borderRadius: BorderRadius.circular(99)),
                        child: Text(badge!, overflow: TextOverflow.ellipsis, style: AppText.label(size: 11, color: AppColors.terracotta)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: AppText.headline(size: 34)),
              ),
              const SizedBox(height: 2),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.label()),
            ],
          ),
        ),
      ),
    );
  }
}
