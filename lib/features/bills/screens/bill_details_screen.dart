import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/features/store/providers/store_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/bills_provider.dart';
import '../../../shared/domain/models/bill.dart';
import '../../../core/services/pdf_service.dart';

class BillDetailsScreen extends ConsumerStatefulWidget {
  final int billId;

  const BillDetailsScreen({
    super.key,
    required this.billId,
  });

  @override
  ConsumerState<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends ConsumerState<BillDetailsScreen> {
  bool _isGeneratingPdf = false;

  Future<File> _generatePdf(Bill bill) async {
    setState(() => _isGeneratingPdf = true);

    try {
      final pdfService = ref.read(pdfServiceProvider);
      final storeAsync = ref.read(storeProvider);
      final store = storeAsync.value;
      
      final pdfFile = await pdfService.generatePatientBill(
        storeDetails: {
          'name': store?.name,
          'address': store?.address,
          'phone': store?.phone,
          'dl_number': store?.dlNumber,
          'gst_number': store?.gstNumber,
        },
        billDetails: {
          'id': bill.id,
          'bill_date': bill.date.toIso8601String(),
          'patient_name': bill.patientName,
          'patient_phone': bill.patientPhone,
          'total_amount': bill.totalAmount,
          'discount': bill.adjustedAmount != null ? 
              bill.totalAmount - bill.adjustedAmount! : 0,
        },
        items: bill.items.map((item) => {
          'name': item.medicine ?? item.name,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
        }).toList(),
      );

      return pdfFile;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      rethrow;
    } finally {
      if (mounted) {
        setState(() => _isGeneratingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Bill #${widget.billId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: _isGeneratingPdf
                ? null
                : () async {
                    final bill = ref.read(billsProvider).value?.firstWhere(
                          (b) => b.id == widget.billId,
                        );
                    if (bill != null) {
                      final pdfFile = await _generatePdf(bill);
                      if (mounted) {
                        final pdfService = ref.read(pdfServiceProvider);
                        await pdfService.printPDF(pdfFile);
                      }
                    }
                  },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _isGeneratingPdf
                ? null
                : () async {
                    final bill = ref.read(billsProvider).value?.firstWhere(
                          (b) => b.id == widget.billId,
                        );
                    if (bill != null) {
                      final pdfFile = await _generatePdf(bill);
                      if (mounted) {
                        final pdfService = ref.read(pdfServiceProvider);
                        await pdfService.sharePDF(pdfFile);
                      }
                    }
                  },
          ),
        ],
      ),
      body: ref.watch(billsProvider).when(
            data: (bills) {
              final bill = bills.firstWhere(
                (b) => b.id == widget.billId,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (bill.imagePath != null)
                      AppCard(
                        child: Image.file(
                          File(bill.imagePath!),
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                    const SizedBox(height: AppTheme.spacing16),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            title: 'Bill Type',
                            value: bill.type.toUpperCase(),
                            icon: Icons.receipt,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing16),
                        Expanded(
                          child: _InfoCard(
                            title: 'Payment Status',
                            value: (bill.paymentStatus ?? 'pending').toUpperCase(),
                            icon: Icons.payments,
                            valueColor: bill.paymentStatus == 'paid'
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacing16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Patient Details',
                              style: theme.titleLarge,
                            ),
                            const SizedBox(height: AppTheme.spacing16),
                            _InfoRow(
                              label: 'Name',
                              value: bill.patientName ?? 'N/A',
                            ),
                            if (bill.patientPhone != null) ...[
                              const SizedBox(height: AppTheme.spacing8),
                              _InfoRow(
                                label: 'Phone',
                                value: bill.patientPhone!,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacing16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bill Details',
                              style: theme.titleLarge,
                            ),
                            const SizedBox(height: AppTheme.spacing16),
                            _InfoRow(
                              label: 'Date',
                              value:
                                  '${bill.date.day}/${bill.date.month}/${bill.date.year}',
                            ),
                            const SizedBox(height: AppTheme.spacing8),
                            _InfoRow(
                              label: 'Total Amount',
                              value: '₹${bill.totalAmount.toStringAsFixed(2)}',
                              valueStyle: theme.headlineMedium?.copyWith(
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                            if (bill.adjustedAmount != null) ...[
                              const SizedBox(height: AppTheme.spacing8),
                              _InfoRow(
                                label: 'Adjusted Amount',
                                value:
                                    '₹${bill.adjustedAmount!.toStringAsFixed(2)}',
                              ),
                            ],
                            if (bill.adjustmentNote != null) ...[
                              const SizedBox(height: AppTheme.spacing8),
                              _InfoRow(
                                label: 'Adjustment Note',
                                value: bill.adjustmentNote!,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    if (bill.analysis != null)
                      AppCard(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Analysis',
                                style: theme.titleLarge,
                              ),
                              const SizedBox(height: AppTheme.spacing16),
                              // AI analysis results will be displayed here when available
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppTheme.spacing32),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Delete',
                            isOutlined: true,
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Bill'),
                                  content: const Text(
                                    'Are you sure you want to delete this bill?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true && mounted) {
                                final navigator = Navigator.of(context);
                                await ref
                                    .read(billsProvider.notifier)
                                    .deleteBill(widget.billId);
                                if (mounted) {
                                  navigator.pop();
                                }
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing16),
                        Expanded(
                          child: AppButton(
                            label: bill.paymentStatus == 'paid'
                                ? 'Mark as Pending'
                                : 'Mark as Paid',
                            onPressed: () async {
                              final updatedBill = bill.copyWith(
                                paymentStatus:
                                    bill.paymentStatus == 'paid' ? 'pending' : 'paid',
                              );
                              await ref
                                  .read(billsProvider.notifier)
                                  .updateBill(updatedBill);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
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
                    style: theme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: AppTheme.spacing8),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              value,
              style: theme.titleLarge?.copyWith(
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: valueStyle ?? theme.bodyLarge,
        ),
      ],
    );
  }
}