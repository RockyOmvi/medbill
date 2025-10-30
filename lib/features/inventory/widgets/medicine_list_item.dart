import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../models/medicine.dart';
import 'package:intl/intl.dart';

class MedicineListItem extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onTap;

  const MedicineListItem({
    super.key,
    required this.medicine,
    required this.onTap,
  });

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Color _getStockIndicatorColor() {
    if (!medicine.isActive) return Colors.grey;
    if (medicine.currentStock <= 0) return Colors.red;
    if (medicine.currentStock <= medicine.minStockLevel) return Colors.orange;
    return Colors.green;
  }

  String _getStockStatus() {
    if (!medicine.isActive) return 'Inactive';
    if (medicine.currentStock <= 0) return 'Out of Stock';
    if (medicine.currentStock <= medicine.minStockLevel) return 'Low Stock';
    return 'In Stock';
  }

  @override
  Widget build(BuildContext context) {
    final stockColor = _getStockIndicatorColor();
    final theme = Theme.of(context).textTheme;
    final isExpiringSoon = medicine.expiryDate
        .isBefore(DateTime.now().add(const Duration(days: 90)));

    return AppCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medicine.name,
                        style: theme.titleMedium,
                      ),
                      const SizedBox(height: AppTheme.spacing4),
                      Text(
                        medicine.manufacturer,
                        style: theme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing12,
                    vertical: AppTheme.spacing4,
                  ),
                  decoration: BoxDecoration(
                    color: stockColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: stockColor),
                  ),
                  child: Text(
                    _getStockStatus(),
                    style: theme.labelSmall?.copyWith(color: stockColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock',
                        style: theme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing4),
                      Text(
                        '${medicine.currentStock} ${medicine.unit ?? 'units'}',
                        style: theme.titleSmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MRP',
                        style: theme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing4),
                      Text(
                        '₹${medicine.mrp.toStringAsFixed(2)}',
                        style: theme.titleSmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selling Price',
                        style: theme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing4),
                      Text(
                        '₹${medicine.sellingPrice.toStringAsFixed(2)}',
                        style: theme.titleSmall?.copyWith(
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (medicine.composition != null ||
                medicine.category != null ||
                isExpiringSoon) ...[
              const SizedBox(height: AppTheme.spacing12),
              const Divider(),
              const SizedBox(height: AppTheme.spacing12),
              Row(
                children: [
                  if (medicine.composition != null)
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Composition',
                            style: theme.labelSmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacing4),
                          Text(
                            medicine.composition!,
                            style: theme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  if (medicine.category != null) ...[
                    if (medicine.composition != null)
                      const SizedBox(width: AppTheme.spacing16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Category',
                            style: theme.labelSmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacing4),
                          Text(
                            medicine.category!,
                            style: theme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (isExpiringSoon) ...[
              const SizedBox(height: AppTheme.spacing12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing12,
                  vertical: AppTheme.spacing8,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: AppTheme.spacing8),
                    Text(
                      'Expires on ${_formatDate(medicine.expiryDate)}',
                      style: theme.labelMedium?.copyWith(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}