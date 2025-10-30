import 'package:flutter/material.dart';
import '../dialogs/edit_bill_dialog.dart';
import '../../../shared/domain/models/bill.dart';
import '../../../shared/services/export_service.dart';
import '../../../features/store/models/store.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

mixin BillManagementMixin {
  Future<void> exportBill(
    BuildContext context,
    Bill bill,
    ExportService exportService,
  ) async {
    try {
      // Store information should be retrieved from store provider
      final mockStore = Store(
        name: 'Test Store',
        address: 'Test Address',
        phone: '1234567890',
        themeColor: '#2196F3',
        currencySymbol: '₹',
      );
      final file = await exportService.exportBillToPdf(bill, mockStore);
      final directory = await getDownloadsDirectory();
      final downloadPath = '${directory!.path}/bill_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await file.copy(downloadPath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bill exported to $downloadPath'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                if (Platform.isWindows) {
                  Process.run('explorer', [downloadPath]);
                } else if (Platform.isMacOS) {
                  Process.run('open', [downloadPath]);
                } else if (Platform.isLinux) {
                  Process.run('xdg-open', [downloadPath]);
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting bill: $e')),
        );
      }
    }
  }

  Future<void> editBill(
    BuildContext context,
    Bill bill,
    Function(Bill) onSave,
  ) async {
    final result = await showDialog<Bill>(
      context: context,
      builder: (context) => EditBillDialog(bill: bill),
    );

    if (result != null) {
      await onSave(result);
    }
  }

  Future<bool> confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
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
    ) ?? false;
  }
}