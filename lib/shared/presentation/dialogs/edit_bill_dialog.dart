import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/models/bill.dart';

class EditBillDialog extends StatefulWidget {
  final Bill bill;

  const EditBillDialog({super.key, required this.bill});

  @override
  State<EditBillDialog> createState() => _EditBillDialogState();
}

class _EditBillDialogState extends State<EditBillDialog> {
  late TextEditingController _totalAmountController;
  late TextEditingController _adjustedAmountController;
  late TextEditingController _adjustmentNoteController;
  late TextEditingController _nameController;
  late TextEditingController _billNumberController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _totalAmountController =
        TextEditingController(text: widget.bill.totalAmount.toString());
    _adjustedAmountController = TextEditingController(
        text: widget.bill.adjustedAmount?.toString() ?? '');
    _adjustmentNoteController =
        TextEditingController(text: widget.bill.adjustmentNote ?? '');
    _nameController = TextEditingController(
        text: widget.bill.type == BillType.patient
            ? widget.bill.patientName
            : widget.bill.distributorName);
    _billNumberController =
        TextEditingController(text: widget.bill.billNumber ?? '');
    _selectedDate = widget.bill.date;
  }

  @override
  void dispose() {
    _totalAmountController.dispose();
    _adjustedAmountController.dispose();
    _adjustmentNoteController.dispose();
    _nameController.dispose();
    _billNumberController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          'Edit ${widget.bill.type == BillType.patient ? "Patient" : "Distributor"} Bill'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: widget.bill.type == BillType.patient
                    ? 'Patient Name'
                    : 'Distributor Name',
              ),
            ),
            if (widget.bill.type == BillType.distributor)
              TextField(
                controller: _billNumberController,
                decoration: const InputDecoration(
                  labelText: 'Bill Number',
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  ),
                ),
                TextButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('Change'),
                ),
              ],
            ),
            TextField(
              controller: _totalAmountController,
              decoration: const InputDecoration(
                labelText: 'Total Amount',
                prefixText: '₹',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
            ),
            TextField(
              controller: _adjustedAmountController,
              decoration: const InputDecoration(
                labelText: 'Adjusted Amount (if any)',
                prefixText: '₹',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
            ),
            TextField(
              controller: _adjustmentNoteController,
              decoration: const InputDecoration(
                labelText: 'Adjustment Note',
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
            final adjustedAmount =
                double.tryParse(_adjustedAmountController.text);

            final updatedBill = widget.bill.copyWith(
              date: _selectedDate,
              totalAmount: totalAmount,
              adjustedAmount: adjustedAmount,
              adjustmentNote: _adjustmentNoteController.text.isNotEmpty
                  ? _adjustmentNoteController.text
                  : null,
              patientName: widget.bill.type == BillType.patient
                  ? _nameController.text
                  : null,
              distributorName: widget.bill.type == BillType.distributor
                  ? _nameController.text
                  : null,
              billNumber: widget.bill.type == BillType.distributor
                  ? _billNumberController.text
                  : null,
            );

            Navigator.pop(context, updatedBill);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}