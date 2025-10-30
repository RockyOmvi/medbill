import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class DistributorBill {
  final int id;
  final String distributorName;
  final String? billNumber;
  final DateTime billDate;
  final double totalAmount;
  final double? adjustedAmount;
  final String? adjustmentNote;
  final String? imagePath;

  DistributorBill({
    required this.id,
    required this.distributorName,
    this.billNumber,
    required this.billDate,
    required this.totalAmount,
    this.adjustedAmount,
    this.adjustmentNote,
    this.imagePath,
  });
}

final distributorBillsProvider = FutureProvider<List<DistributorBill>>((ref) async {
  // Replace with actual data fetching logic
  await Future.delayed(const Duration(seconds: 1));
  return [
    DistributorBill(
      id: 1,
      distributorName: 'Sun Pharma',
      billNumber: 'INV-12345',
      billDate: DateTime.now(),
      totalAmount: 5000.00,
      adjustedAmount: 4800.00,
      adjustmentNote: 'Discount applied',
    ),
    DistributorBill(
      id: 2,
      distributorName: 'Cipla',
      billNumber: 'INV-67890',
      billDate: DateTime.now().subtract(const Duration(days: 5)),
      totalAmount: 7500.00,
    ),
  ];
});

class DistributorBillsPage extends ConsumerStatefulWidget {
  const DistributorBillsPage({super.key});

  @override
  ConsumerState<DistributorBillsPage> createState() => _DistributorBillsPageState();
}

class _DistributorBillsPageState extends ConsumerState<DistributorBillsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final billsAsync = ref.watch(distributorBillsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Distributor Bills'),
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
      body: billsAsync.when(
        data: (bills) => DataTable2(
          columns: const [
            DataColumn2(label: Text('Distributor'), size: ColumnSize.L),
            DataColumn2(label: Text('Bill Number'), size: ColumnSize.M),
            DataColumn2(label: Text('Date'), size: ColumnSize.M),
            DataColumn2(label: Text('Amount'), numeric: true, size: ColumnSize.M),
            DataColumn2(label: Text('Adjusted'), numeric: true, size: ColumnSize.M),
            DataColumn2(label: Text('Actions'), size: ColumnSize.S),
          ],
          empty: Center(
            child: Text(
              'No bills found',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          rows: bills
              .map((bill) => DataRow2(
                    cells: [
                      DataCell(Text(bill.distributorName)),
                      DataCell(Text(bill.billNumber ?? 'N/A')),
                      DataCell(Text(DateFormat('MMM d, y').format(bill.billDate))),
                      DataCell(Text('₹${bill.totalAmount}')),
                      DataCell(Text(bill.adjustedAmount != null
                          ? '₹${bill.adjustedAmount}'
                          : '-')),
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
                              onPressed: () => _deleteBill(bill.id),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ))
              .toList(),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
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

  void _showBillDetails(DistributorBill bill) {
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
              Text('Distributor: ${bill.distributorName}'),
              Text('Bill Number: ${bill.billNumber ?? "N/A"}'),
              Text('Date: ${DateFormat('MMMM d, y').format(bill.billDate)}'),
              Text('Amount: ₹${bill.totalAmount}'),
              if (bill.adjustedAmount != null) ...[
                Text('Adjusted Amount: ₹${bill.adjustedAmount}'),
                Text('Adjustment Note: ${bill.adjustmentNote ?? "No note"}'),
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

  void _editBill(DistributorBill bill) {
    // Edit functionality will be implemented here
  }

  Future<void> _deleteBill(int id) async {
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
      // Delete functionality will be implemented here
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}