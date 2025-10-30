import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

enum TimeRange { week, month, quarter, year }

final timeRangeProvider = StateProvider<TimeRange>((ref) => TimeRange.month);

final salesAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  // In a real app, you'd fetch this data from a repository
  await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
  return {
    'totalSales': 12500.00,
    'salesData': [
      const FlSpot(0, 1200), 
      const FlSpot(1, 1800),
      const FlSpot(2, 1500),
      const FlSpot(3, 2200),
      const FlSpot(4, 1800),
      const FlSpot(5, 2500),
      const FlSpot(6, 2300),
    ]
  };
});

final inventoryAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return {
    'lowStockCount': 5,
    'expiringSoonCount': 2,
    'outOfStockCount': 1,
  };
});

final profitAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return {
    'profitMargin': 25.5,
  };
});

class AnalyticsDashboard extends ConsumerWidget {
  const AnalyticsDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesData = ref.watch(salesAnalyticsProvider);
    final inventoryData = ref.watch(inventoryAnalyticsProvider);
    final profitData = ref.watch(profitAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        actions: [
          PopupMenuButton<TimeRange>(
            onSelected: (range) => ref.read(timeRangeProvider.notifier).state = range,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: TimeRange.week,
                child: Text('Last Week'),
              ),
              const PopupMenuItem(
                value: TimeRange.month,
                child: Text('Last Month'),
              ),
              const PopupMenuItem(
                value: TimeRange.quarter,
                child: Text('Last Quarter'),
              ),
              const PopupMenuItem(
                value: TimeRange.year,
                child: Text('Last Year'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Revenue Overview Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Revenue Overview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: salesData.when(
                        data: (data) => LineChart(
                          LineChartData(
                            lineBarsData: [
                              LineChartBarData(
                                spots: data['salesData'],
                                isCurved: true,
                                barWidth: 3,
                                color: Theme.of(context).primaryColor,
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                                ),
                              ),
                            ],
                          ),
                        ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Center(child: Text('Error: $error')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick Stats Row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Total Sales',
                    value: salesData.whenOrNull(
                      data: (data) => '₹${data['totalSales'].toStringAsFixed(2)}',
                    ) ?? 'Loading...',
                    icon: Icons.payments,
                    trend: '+5.2%',
                    isPositiveTrend: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    title: 'Profit Margin',
                    value: profitData.whenOrNull(
                      data: (data) => '${data['profitMargin'].toStringAsFixed(1)}%',
                    ) ?? 'Loading...',
                    icon: Icons.trending_up,
                    trend: '+2.1%',
                    isPositiveTrend: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Inventory Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Inventory Status',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    inventoryData.when(
                      data: (data) => Column(
                        children: [
                          _InventoryStatusRow(
                            label: 'Low Stock Items',
                            value: data['lowStockCount'].toString(),
                            color: Colors.orange,
                          ),
                          const SizedBox(height: 8),
                          _InventoryStatusRow(
                            label: 'Expiring Soon',
                            value: data['expiringSoonCount'].toString(),
                            color: Colors.red,
                          ),
                          const SizedBox(height: 8),
                          _InventoryStatusRow(
                            label: 'Out of Stock',
                            value: data['outOfStockCount'].toString(),
                            color: Colors.grey,
                          ),
                        ],
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => Center(child: Text('Error: $error')),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String trend;
  final bool isPositiveTrend;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.trend,
    required this.isPositiveTrend,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  isPositiveTrend
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  size: 16,
                  color: isPositiveTrend ? Colors.green : Colors.red,
                ),
                Text(
                  trend,
                  style: TextStyle(
                    color: isPositiveTrend ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryStatusRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InventoryStatusRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(label),
          ],
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}