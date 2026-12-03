class DashboardStats {
  const DashboardStats({
    required this.totalPaintings,
    required this.availablePaintings,
    required this.soldPaintings,
    required this.totalOrders,
    required this.pendingOrders,
    required this.pendingCommissions,
    required this.newCommissions,
    required this.revenue,
  });

  final int totalPaintings;
  final int availablePaintings;
  final int soldPaintings;
  final int totalOrders;
  final int pendingOrders;
  final int pendingCommissions;
  final int newCommissions;
  final int revenue;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    int n(String key) => (json[key] as num? ?? 0).toInt();
    return DashboardStats(
      totalPaintings: n('total_paintings'),
      availablePaintings: n('available_paintings'),
      soldPaintings: n('sold_paintings'),
      totalOrders: n('total_orders'),
      pendingOrders: n('pending_orders'),
      pendingCommissions: n('pending_commissions'),
      newCommissions: n('new_commissions'),
      revenue: n('revenue'),
    );
  }
}
