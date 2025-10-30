import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/domain/models/bill.dart';
import '../../../bills/providers/bills_provider.dart';

class PatientBillsPage extends ConsumerStatefulWidget {
  const PatientBillsPage({super.key});

  @override
  ConsumerState<PatientBillsPage> createState() => _PatientBillsPageState();
}

class _PatientBillsPageState extends ConsumerState<PatientBillsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Bills'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search bills...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (value) {
                // Search functionality will be implemented here
              },
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Consumer(
                builder: (context, ref, _) {
                  // Mock statistics for now
                  final stats = {
                    'totalBills': 25,
                    'totalAmount': 15000.0,
                    'averageAmount': 600.0,
                  };

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatCard(
                        title: 'Total Bills',
                        value: '${stats['totalBills']}',
                        icon: Icons.receipt,
                      ),
                      _StatCard(
                        title: 'Total Amount',
                        value: '₹${(stats['totalAmount'] as double).toStringAsFixed(2)}',
                        icon: Icons.currency_rupee,
                      ),
                      _StatCard(
                        title: 'Discounted Bills',
                        value: '0', //stats.totalDiscount > 0 ? '₹${stats.totalNetAmount.toStringAsFixed(2)}' : '-',
                        icon: Icons.edit_note,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Consumer(
                builder: (context, ref, _) {
                  final billsAsync = ref.watch(billsProvider);

                  return billsAsync.when(
                    data: (bills) => Card(
                      child: DataTable2(
                        columns: const [
                          DataColumn2(
                            label: Text('Patient Name'),
                            size: ColumnSize.L,
                          ),
                          DataColumn2(
                            label: Text('Date'),
                            size: ColumnSize.M,
                          ),
                          DataColumn2(
                            label: Text('Amount'),
                            numeric: true,
                            size: ColumnSize.M,
                          ),
                          DataColumn2(
                            label: Text('Adjusted'),
                            numeric: true,
                            size: ColumnSize.M,
                          ),
                          DataColumn2(
                            label: Text('Actions'),
                            size: ColumnSize.S,
                          ),
                        ],
                        empty: Center(
                          child: Text(
                            'No bills found',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        rows: bills.map((bill) => DataRow2(
                          cells: [
                            DataCell(Text(bill.patientName ?? 'N/A')),
                            DataCell(Text(DateFormat('MMM d, y').format(bill.date))),
                            DataCell(Text('₹${bill.totalAmount.toStringAsFixed(2)}')),
                            DataCell(Text(bill.adjustedAmount != null ? '₹${bill.adjustedAmount!.toStringAsFixed(2)}' : '-')),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.visibility),
                                    onPressed: () => _showBillDetails(bill),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _editBill(bill),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _deleteBill(bill.id?.toString() ?? '0'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )).toList(),
                      ),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.go('/scanner');
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Bill'),
      ),
    );
  }

  void _showBillDetails(Bill bill) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bill Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bill.imagePath != null)
                Image.file(
                  File(bill.imagePath!),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              const SizedBox(height: 16),
              Text('Patient: ${bill.patientName ?? 'N/A'}'),
              Text('Phone: ${bill.patientPhone ?? 'N/A'}'),
              Text('Type: ${bill.type.toString()}'),
              Text('Date: ${DateFormat('MMMM d, y').format(bill.date)}'),
              Text('Total Amount: ₹${bill.totalAmount}'),
              if (bill.adjustedAmount != null) ...[
                Text('Adjusted Amount: ₹${bill.adjustedAmount!.toStringAsFixed(2)}'),
                if (bill.adjustmentNote != null)
                  Text('Notes: ${bill.adjustmentNote}'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _editBill(Bill bill) {
    // Edit functionality will be implemented here
  }

  Future<void> _deleteBill(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bill'),
        content: const Text('Are you sure you want to delete this bill?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(billsProvider.notifier).deleteBill(int.tryParse(id) ?? 0);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.secondaryContainer,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}