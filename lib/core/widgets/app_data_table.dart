import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppDataTable extends StatelessWidget {
  final List<String> columns;
  final List<Map<String, dynamic>> rows;
  final Function(Map<String, dynamic>)? onRowTap;
  final bool isLoading;
  final String? emptyMessage;
  final double? rowHeight;

  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.isLoading = false,
    this.emptyMessage,
    this.rowHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (rows.isEmpty) {
      return Center(
        child: Text(
          emptyMessage ?? 'No data available',
          style: AppTheme.bodyLarge,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        dataRowMinHeight: rowHeight ?? 56.0,
        dataRowMaxHeight: rowHeight ?? 56.0,
        headingRowHeight: 48.0,
        horizontalMargin: AppTheme.spacing16,
        columnSpacing: AppTheme.spacing24,
        columns: columns.map((column) {
          return DataColumn(
            label: Text(
              column,
              style: AppTheme.labelLarge,
            ),
          );
        }).toList(),
        rows: rows.map((row) {
          return DataRow(
            onSelectChanged: onRowTap != null ? (_) => onRowTap!(row) : null,
            cells: columns.map((column) {
              final value = row[column.toLowerCase().replaceAll(' ', '_')] ?? '';
              return DataCell(
                Text(
                  value.toString(),
                  style: AppTheme.bodyMedium,
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}