import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_data_table.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/bills_provider.dart';
import '../../../shared/domain/models/bill.dart';
import '../widgets/bill_filter_dialog.dart';

class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _filterType;
  double? _minAmount;
  double? _maxAmount;

  @override
  Widget build(BuildContext context) {
    final billsAsync = ref.watch(billsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bills'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add-bill'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Today\'s Bills',
                        value: billsAsync.when(
                          data: (bills) => bills
                              .where((b) =>
                                  b.date.year == DateTime.now().year &&
                                  b.date.month == DateTime.now().month &&
                                  b.date.day == DateTime.now().day)
                              .length
                              .toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        icon: Icons.today,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing16),
                    Expanded(
                      child: _StatCard(
                        title: 'Today\'s Revenue',
                        value: billsAsync.when(
                          data: (bills) {
                            final todayBills = bills.where((b) =>
                                b.date.year == DateTime.now().year &&
                                b.date.month == DateTime.now().month &&
                                b.date.day == DateTime.now().day);
                            final total = todayBills.fold<double>(
                                0, (sum, bill) => sum + bill.totalAmount);
                            return '₹${total.toStringAsFixed(2)}';
                          },
                          loading: () => '...',
                          error: (_, __) => '₹0.00',
                        ),
                        icon: Icons.payments,
                        iconColor: Colors.green,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing16),
                    Expanded(
                      child: _StatCard(
                        title: 'Pending Payments',
                        value: billsAsync.when(
                          data: (bills) {
                            final pending = bills
                                .where((b) => b.paymentStatus == 'pending')
                                .length;
                            return pending.toString();
                          },
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        icon: Icons.pending_actions,
                        iconColor: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            Expanded(
              child: AppCard(
                child: billsAsync.when(
                  data: (bills) {
                    final filteredBills = _filterBills(bills);
                    return AppDataTable(
                      columns: const [
                        'Date',
                        'Bill No',
                        'Patient',
                        'Amount',
                        'Status',
                      ],
                      rows: filteredBills.map((bill) {
                        return {
                          'date': _formatDate(bill.date),
                          'bill_no': '#${bill.id}',
                          'patient': bill.patientName ?? 'N/A',
                          'amount': '₹${bill.totalAmount.toStringAsFixed(2)}',
                          'status': _getStatusChip(bill.paymentStatus ?? 'pending'),
                        };
                      }).toList(),
                      onRowTap: (row) {
                        final billId = row['bill_no'].toString().substring(1);
                        context.push('/bill/$billId');
                      },
                      emptyMessage: 'No bills found',
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (error, _) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        Text(
                          'Error: $error',
                          style: AppTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        AppButton(
                          label: 'Retry',
                          onPressed: () {
                            final _ = ref.refresh(billsProvider);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => BillFilterDialog(
        startDate: _startDate,
        endDate: _endDate,
        type: _filterType,
        minAmount: _minAmount,
        maxAmount: _maxAmount,
      ),
    );

    if (result != null) {
      setState(() {
        _startDate = result['startDate'] as DateTime?;
        _endDate = result['endDate'] as DateTime?;
        _filterType = result['type'] as String?;
        _minAmount = result['minAmount'] as double?;
        _maxAmount = result['maxAmount'] as double?;
      });
    }
  }

  List<Bill> _filterBills(List<Bill> bills) {
    return bills.where((bill) {
      if (_startDate != null &&
          bill.date.isBefore(_startDate!.subtract(const Duration(days: 1)))) {
        return false;
      }
      if (_endDate != null &&
          bill.date.isAfter(_endDate!.add(const Duration(days: 1)))) {
        return false;
      }
      if (_filterType != null && bill.type.toString() != _filterType) {
        return false;
      }
      if (_minAmount != null && bill.totalAmount < _minAmount!) {
        return false;
      }
      if (_maxAmount != null && bill.totalAmount > _maxAmount!) {
        return false;
      }
      return true;
    }).toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _getStatusChip(String status) {
    Color color;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'paid':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'pending':
        color = Colors.orange;
        icon = Icons.pending;
        break;
      case 'cancelled':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing8,
        vertical: AppTheme.spacing4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color,
          ),
          const SizedBox(width: AppTheme.spacing4),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? iconColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: iconColor ?? AppTheme.primaryBlue,
              ),
              const SizedBox(width: AppTheme.spacing8),
              Text(
                title,
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            value,
            style: AppTheme.headlineMedium,
          ),
        ],
      ),
    );
  }
}