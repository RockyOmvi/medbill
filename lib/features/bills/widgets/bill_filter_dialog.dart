import 'package:flutter/material.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/theme/app_theme.dart';

class BillFilterDialog extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? type;
  final double? minAmount;
  final double? maxAmount;

  const BillFilterDialog({
    super.key,
    this.startDate,
    this.endDate,
    this.type,
    this.minAmount,
    this.maxAmount,
  });

  @override
  State<BillFilterDialog> createState() => _BillFilterDialogState();
}

class _BillFilterDialogState extends State<BillFilterDialog> {
  late DateTime? _startDate;
  late DateTime? _endDate;
  late String? _type;
  final _minAmountController = TextEditingController();
  final _maxAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _startDate = widget.startDate;
    _endDate = widget.endDate;
    _type = widget.type;
    _minAmountController.text = widget.minAmount?.toString() ?? '';
    _maxAmountController.text = widget.maxAmount?.toString() ?? '';
  }

  @override
  void dispose() {
    _minAmountController.dispose();
    _maxAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Filter Bills',
                style: AppTheme.headlineMedium,
              ),
              const SizedBox(height: AppTheme.spacing24),
              Row(
                children: [
                  Expanded(
                    child: _DatePicker(
                      label: 'Start Date',
                      selectedDate: _startDate,
                      onDateSelected: (date) {
                        setState(() => _startDate = date);
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: _DatePicker(
                      label: 'End Date',
                      selectedDate: _endDate,
                      onDateSelected: (date) {
                        setState(() => _endDate = date);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing16),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: AppTheme.inputDecoration(
                  labelText: 'Bill Type',
                ),
                items: const [
                  DropdownMenuItem(
                    value: null,
                    child: Text('All'),
                  ),
                  DropdownMenuItem(
                    value: 'cash',
                    child: Text('Cash'),
                  ),
                  DropdownMenuItem(
                    value: 'credit',
                    child: Text('Credit'),
                  ),
                  DropdownMenuItem(
                    value: 'insurance',
                    child: Text('Insurance'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _type = value);
                },
              ),
              const SizedBox(height: AppTheme.spacing16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _minAmountController,
                      labelText: 'Min Amount',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: AppTextField(
                      controller: _maxAmountController,
                      labelText: 'Max Amount',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'Clear',
                    isOutlined: true,
                    onPressed: () {
                      Navigator.of(context).pop({
                        'startDate': null,
                        'endDate': null,
                        'type': null,
                        'minAmount': null,
                        'maxAmount': null,
                      });
                    },
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  AppButton(
                    label: 'Apply',
                    onPressed: () {
                      Navigator.of(context).pop({
                        'startDate': _startDate,
                        'endDate': _endDate,
                        'type': _type,
                        'minAmount': _minAmountController.text.isEmpty
                            ? null
                            : double.tryParse(_minAmountController.text),
                        'maxAmount': _maxAmountController.text.isEmpty
                            ? null
                            : double.tryParse(_maxAmountController.text),
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePicker extends StatelessWidget {
  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;

  const _DatePicker({
    required this.label,
    this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: AppTheme.spacing8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            onDateSelected(date);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing12,
              vertical: AppTheme.spacing8,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate == null
                      ? 'Select Date'
                      : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                ),
                const Icon(Icons.calendar_today, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}