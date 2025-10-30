import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/medicine_provider.dart';
import '../models/medicine.dart';
import '../models/purchase_order.dart';

class PurchaseOrderItemDialog extends ConsumerStatefulWidget {
  final PurchaseOrderItem? item;

  const PurchaseOrderItemDialog({
    super.key,
    this.item,
  });

  @override
  ConsumerState<PurchaseOrderItemDialog> createState() =>
      _PurchaseOrderItemDialogState();
}

class _PurchaseOrderItemDialogState
    extends ConsumerState<PurchaseOrderItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _discountController = TextEditingController();
  final _taxController = TextEditingController();

  Medicine? _selectedMedicine;
  double _total = 0;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _selectedMedicine = widget.item!.medicine;
      _quantityController.text = widget.item!.quantity.toString();
      _unitPriceController.text = widget.item!.unitPrice.toString();
      _discountController.text = widget.item!.discount?.toString() ?? '';
      _taxController.text = widget.item!.tax?.toString() ?? '';
      _calculateTotal();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    if (_quantityController.text.isEmpty ||
        _unitPriceController.text.isEmpty) {
      setState(() => _total = 0);
      return;
    }

    double quantity = double.tryParse(_quantityController.text) ?? 0;
    double unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    double discount =
        double.tryParse(_discountController.text) ?? 0;
    double tax = double.tryParse(_taxController.text) ?? 0;

    double subtotal = quantity * unitPrice;
    double discountAmount = (discount / 100) * subtotal;
    double afterDiscount = subtotal - discountAmount;
    double taxAmount = (tax / 100) * afterDiscount;
    double total = afterDiscount + taxAmount;

    setState(() => _total = total);
  }

  bool _validateForm() {
    if (_selectedMedicine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a medicine'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
    if (!_formKey.currentState!.validate()) return false;
    return true;
  }

  void _onSave() {
    if (!_validateForm()) return;

    final quantity = double.parse(_quantityController.text);
    final unitPrice = double.parse(_unitPriceController.text);
    final discount = _discountController.text.isNotEmpty
        ? double.parse(_discountController.text)
        : null;
    final tax = _taxController.text.isNotEmpty
        ? double.parse(_taxController.text)
        : null;

    final item = PurchaseOrderItem(
      medicine: _selectedMedicine!,
      quantity: quantity.toInt(),
      unitPrice: unitPrice,
      discount: discount,
      tax: tax,
      totalPrice: _total,
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.item == null ? 'Add Item' : 'Edit Item',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing16),
              ref.watch(medicineProviderProvider).when(
                    data: (medicines) => AppDropdown<Medicine>(
                      value: _selectedMedicine,
                      labelText: 'Select Medicine',
                      items: medicines
                          .where((m) => m.isActive)
                          .map((medicine) => DropdownMenuItem(
                                value: medicine,
                                child: Text(medicine.name),
                              ))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedMedicine = value),
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) =>
                        const Text('Error loading medicines'),
                  ),
              const SizedBox(height: AppTheme.spacing16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _quantityController,
                      labelText: 'Quantity',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateTotal(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid number';
                        }
                        if (double.parse(value) <= 0) {
                          return 'Must be greater than 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: AppTextField(
                      controller: _unitPriceController,
                      labelText: 'Unit Price',
                      // prefixText: // Not supported by AppTextField '₹',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateTotal(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid number';
                        }
                        if (double.parse(value) <= 0) {
                          return 'Must be greater than 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _discountController,
                      labelText: 'Discount %',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateTotal(),
                      validator: (value) {
                        if (value?.isEmpty ?? true) return null;
                        if (double.tryParse(value!) == null) {
                          return 'Invalid number';
                        }
                        final discount = double.parse(value);
                        if (discount < 0 || discount > 100) {
                          return 'Must be between 0-100';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: AppTextField(
                      controller: _taxController,
                      labelText: 'Tax %',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateTotal(),
                      validator: (value) {
                        if (value?.isEmpty ?? true) return null;
                        if (double.tryParse(value!) == null) {
                          return 'Invalid number';
                        }
                        final tax = double.parse(value);
                        if (tax < 0 || tax > 100) {
                          return 'Must be between 0-100';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing24),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount'),
                    Text(
                      '₹${_total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: AppButton(
                      label: widget.item == null ? 'Add' : 'Update',
                      onPressed: _onSave,
                    ),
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