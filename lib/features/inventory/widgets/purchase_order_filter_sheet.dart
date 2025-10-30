import 'package:flutter/material.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/supplier_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class PurchaseOrderFilterSheet extends ConsumerWidget {
  final String selectedStatus;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? supplierId;
  final Function(String, DateTime?, DateTime?, int?) onApplyFilters;

  const PurchaseOrderFilterSheet({
    super.key,
    required this.selectedStatus,
    required this.startDate,
    required this.endDate,
    required this.supplierId,
    required this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderStatuses = ['pending', 'delivered', 'cancelled'];
    String tempStatus = selectedStatus;
    DateTime? tempStartDate = startDate;
    DateTime? tempEndDate = endDate;
    int? tempSupplierId = supplierId;

    return AppBottomSheet(
      title: 'Filter Orders',
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Status',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              Wrap(
                spacing: AppTheme.spacing8,
                runSpacing: AppTheme.spacing8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: tempStatus.isEmpty,
                    onSelected: (selected) {
                      setState(() => tempStatus = '');
                    },
                  ),
                  ...orderStatuses.map(
                    (status) => FilterChip(
                      label: Text(
                        status[0].toUpperCase() + status.substring(1),
                      ),
                      selected: tempStatus == status,
                      onSelected: (selected) {
                        setState(() => tempStatus = selected ? status : '');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing24),
              Text(
                'Date Range',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('From'),
                      subtitle: Text(
                        tempStartDate != null
                            ? DateFormat('dd/MM/yyyy').format(tempStartDate!)
                            : 'Any',
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: tempStartDate ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() => tempStartDate = date);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('To'),
                      subtitle: Text(
                        tempEndDate != null
                            ? DateFormat('dd/MM/yyyy').format(tempEndDate!)
                            : 'Any',
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: tempEndDate ?? DateTime.now(),
                          firstDate: tempStartDate ?? DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() => tempEndDate = date);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing24),
              Text(
                'Supplier',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              ref.watch(supplierProviderProvider).when(
                    data: (suppliers) {
                      return DropdownButtonFormField<int?>(
                        initialValue: tempSupplierId,
                        decoration: const InputDecoration(
                          hintText: 'Select Supplier',
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('All Suppliers'),
                          ),
                          ...suppliers.map(
                            (supplier) => DropdownMenuItem<int?>(
                              value: supplier.id,
                              child: Text(supplier.name),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => tempSupplierId = value);
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Text('Error loading suppliers'),
                  ),
              const SizedBox(height: AppTheme.spacing24),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Reset',
                      isOutlined: true,
                      onPressed: () {
                        setState(() {
                          tempStatus = '';
                          tempStartDate = null;
                          tempEndDate = null;
                          tempSupplierId = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: AppButton(
                      label: 'Apply',
                      onPressed: () {
                        onApplyFilters(
                          tempStatus,
                          tempStartDate,
                          tempEndDate,
                          tempSupplierId,
                        );
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}