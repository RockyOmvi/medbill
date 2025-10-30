import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/medicine_category_provider.dart';
import '../../../core/widgets/app_button.dart';

class InventoryFilterSheet extends ConsumerWidget {
  final String selectedCategory;
  final bool showLowStock;
  final bool showExpiring;
  final bool showInactive;
  final Function(String, bool, bool, bool) onApplyFilters;

  const InventoryFilterSheet({
    super.key,
    required this.selectedCategory,
    required this.showLowStock,
    required this.showExpiring,
    required this.showInactive,
    required this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(medicineCategoriesProvider);
    String tempCategory = selectedCategory;
    bool tempLowStock = showLowStock;
    bool tempExpiring = showExpiring;
    bool tempInactive = showInactive;

    return AppBottomSheet(
      title: 'Filter Medicines',
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Category',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              Wrap(
                spacing: AppTheme.spacing8,
                runSpacing: AppTheme.spacing8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: tempCategory.isEmpty,
                    onSelected: (selected) {
                      setState(() => tempCategory = '');
                    },
                  ),
                  ...categories.map(
                    (cat) => FilterChip(
                      label: Text(cat),
                      selected: tempCategory == cat,
                      onSelected: (selected) {
                        setState(() => tempCategory = selected ? cat : '');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing24),
              Text(
                'Stock Status',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              CheckboxListTile(
                title: const Text('Show Low Stock Items'),
                value: tempLowStock,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() => tempLowStock = value ?? false);
                },
              ),
              const SizedBox(height: AppTheme.spacing16),
              Text(
                'Expiry',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              CheckboxListTile(
                title: const Text('Show Items Expiring Soon'),
                value: tempExpiring,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() => tempExpiring = value ?? false);
                },
              ),
              const SizedBox(height: AppTheme.spacing16),
              Text(
                'Status',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacing8),
              CheckboxListTile(
                title: const Text('Show Inactive Items'),
                value: tempInactive,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() => tempInactive = value ?? false);
                },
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
                          tempCategory = '';
                          tempLowStock = false;
                          tempExpiring = false;
                          tempInactive = false;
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
                          tempCategory,
                          tempLowStock,
                          tempExpiring,
                          tempInactive,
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