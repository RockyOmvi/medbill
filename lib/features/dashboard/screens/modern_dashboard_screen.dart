import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/modern_metric_card.dart';
import '../../../core/widgets/app_card.dart';
import '../../bills/providers/bills_provider.dart';
import '../../inventory/providers/medicine_provider.dart';
import '../../inventory/providers/supplier_provider.dart';

class ModernDashboardScreen extends ConsumerWidget {
  const ModernDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);
    final medicinesAsync = ref.watch(medicineProviderProvider);
    final suppliersAsync = ref.watch(supplierProviderProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Welcome back!',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'MedBill Dashboard',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Dashboard Content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Metrics Row
                Row(
                  children: [
                    Expanded(
                      child: ModernMetricCard(
                        title: 'Total Sales',
                        value: billsAsync.when(
                          data: (bills) => '₹${_calculateTotalSales(bills)}',
                          loading: () => '...',
                          error: (_, __) => '₹0',
                        ),
                        subtitle: 'This month',
                        icon: Icons.trending_up,
                        gradient: AppTheme.successGradient,
                        showTrend: true,
                        isPositiveTrend: true,
                        trendValue: '+12%',
                        onTap: () => _navigateToBills(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ModernMetricCard(
                        title: 'Low Stock',
                        value: medicinesAsync.when(
                          data: (medicines) => '${_getLowStockCount(medicines)}',
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        subtitle: 'Items need restock',
                        icon: Icons.warning_rounded,
                        gradient: AppTheme.warningGradient,
                        progress: 0.3,
                        onTap: () => _navigateToInventory(context),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Quick Actions
                AppCard(
                  isElevated: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.add_shopping_cart,
                              label: 'New Bill',
                              color: AppTheme.primaryBlue,
                              onTap: () => _navigateToNewBill(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.medication,
                              label: 'Add Medicine',
                              color: AppTheme.successColor,
                              onTap: () => _navigateToAddMedicine(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.camera_alt,
                              label: 'Scan Bill',
                              color: AppTheme.warningColor,
                              onTap: () => _navigateToScanner(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Recent Activity
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Recent Bills',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _navigateToBills(context),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      billsAsync.when(
                        data: (bills) {
                          final recentBills = bills.take(3).toList();
                          if (recentBills.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'No recent bills',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: recentBills.map((bill) => 
                              _RecentBillItem(bill: bill)
                            ).toList(),
                          );
                        },
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        error: (_, __) => const Center(
                          child: Text('Error loading bills'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Statistics Cards
                Row(
                  children: [
                    Expanded(
                      child: ModernInfoCard(
                        title: 'Total Medicines',
                        value: medicinesAsync.when(
                          data: (medicines) => medicines.length.toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        icon: Icons.inventory,
                        iconColor: AppTheme.primaryBlue,
                        onTap: () => _navigateToInventory(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ModernInfoCard(
                        title: 'Active Suppliers',
                        value: suppliersAsync.when(
                          data: (suppliers) => suppliers.where((s) => s.isActive).length.toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        icon: Icons.business,
                        iconColor: AppTheme.successColor,
                        onTap: () => _navigateToSuppliers(context),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 100), // Bottom padding
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _calculateTotalSales(List bills) {
    final total = bills.fold<double>(0, (sum, bill) => sum + (bill.totalAmount ?? 0));
    return total.toStringAsFixed(0);
  }

  int _getLowStockCount(List medicines) {
    return medicines.where((medicine) => (medicine.currentStock ?? 0) < (medicine.minStockLevel ?? 10)).length;
  }

  void _navigateToBills(BuildContext context) {
    // Navigate to bills screen
  }

  void _navigateToInventory(BuildContext context) {
    // Navigate to inventory screen
  }

  void _navigateToNewBill(BuildContext context) {
    // Navigate to new bill screen
  }

  void _navigateToAddMedicine(BuildContext context) {
    // Navigate to add medicine screen
  }

  void _navigateToScanner(BuildContext context) {
    // Navigate to scanner screen
  }

  void _navigateToSuppliers(BuildContext context) {
    // Navigate to suppliers screen
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentBillItem extends StatelessWidget {
  final dynamic bill;

  const _RecentBillItem({required this.bill});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.receipt,
              color: AppTheme.primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bill #${bill.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${bill.totalAmount?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: bill.paymentStatus == 'paid' 
                  ? AppTheme.successColor.withValues(alpha: 0.1)
                  : AppTheme.warningColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              bill.paymentStatus ?? 'pending',
              style: TextStyle(
                color: bill.paymentStatus == 'paid' 
                    ? AppTheme.successColor
                    : AppTheme.warningColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
