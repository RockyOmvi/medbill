import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/core/widgets/app_text_field.dart';
import 'package:medbill/core/widgets/app_button.dart';
import '../../../core/widgets/app_dropdown.dart';
import 'package:medbill/core/theme/app_theme.dart';
import 'package:medbill/features/inventory/providers/medicine_provider.dart';
import 'package:medbill/features/inventory/models/medicine.dart';
import 'package:intl/intl.dart';
import 'package:medbill/features/inventory/providers/medicine_category_provider.dart';

class AddEditMedicineScreen extends ConsumerStatefulWidget {
  final Medicine? medicine;

  const AddEditMedicineScreen({
    super.key,
    this.medicine,
  });

  @override
  ConsumerState<AddEditMedicineScreen> createState() =>
      _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends ConsumerState<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _compositionController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _mrpController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _currentStockController = TextEditingController();
  final _minStockController = TextEditingController();
  final _batchNumberController = TextEditingController();
  final _hsnCodeController = TextEditingController();
  final _packSizeController = TextEditingController();
  final _locationController = TextEditingController();
  final _barcodeController = TextEditingController();

  DateTime _manufactureDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 365));
  String? _selectedCategory;
  String? _selectedUnit;
  bool _isPrescriptionRequired = false;
  bool _isActive = true;
  bool _isProcessing = false;

  final _units = ['Tablet', 'Capsule', 'ML', 'MG', 'GM', 'Bottle', 'Pack'];

  @override
  void initState() {
    super.initState();
    if (widget.medicine != null) {
      _nameController.text = widget.medicine!.name;
      _manufacturerController.text = widget.medicine!.manufacturer;
      _compositionController.text = widget.medicine!.composition ?? '';
      _descriptionController.text = widget.medicine!.description ?? '';
      _mrpController.text = widget.medicine!.mrp.toString();
      _purchasePriceController.text = widget.medicine!.purchasePrice.toString();
      _sellingPriceController.text = widget.medicine!.sellingPrice.toString();
      _currentStockController.text = widget.medicine!.currentStock.toString();
      _minStockController.text = widget.medicine!.minStockLevel.toString();
      _batchNumberController.text = widget.medicine!.batchNumber;
      _hsnCodeController.text = widget.medicine!.hsnCode ?? '';
      _packSizeController.text = widget.medicine!.packSize ?? '';
      _locationController.text = widget.medicine!.location ?? '';
      _barcodeController.text = widget.medicine!.barcode ?? '';

      _manufactureDate = widget.medicine!.manufactureDate;
      _expiryDate = widget.medicine!.expiryDate;
      _selectedCategory = widget.medicine!.category;
      _selectedUnit = widget.medicine!.unit;
      _isPrescriptionRequired = widget.medicine!.isPrescriptionRequired;
      _isActive = widget.medicine!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _compositionController.dispose();
    _descriptionController.dispose();
    _mrpController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _currentStockController.dispose();
    _minStockController.dispose();
    _batchNumberController.dispose();
    _hsnCodeController.dispose();
    _packSizeController.dispose();
    _locationController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isManufactureDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isManufactureDate ? _manufactureDate : _expiryDate,
      firstDate: isManufactureDate
          ? DateTime(2000)
          : _manufactureDate,
      lastDate: isManufactureDate
          ? DateTime.now()
          : DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() {
        if (isManufactureDate) {
          _manufactureDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      final medicine = Medicine(
        id: widget.medicine?.id ?? 0,
        name: _nameController.text,
        manufacturer: _manufacturerController.text,
        mrp: double.parse(_mrpController.text),
        purchasePrice: double.parse(_purchasePriceController.text),
        sellingPrice: double.parse(_sellingPriceController.text),
        currentStock: int.parse(_currentStockController.text),
        minStockLevel: int.parse(_minStockController.text),
        batchNumber: _batchNumberController.text,
        expiryDate: _expiryDate,
        manufactureDate: _manufactureDate,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        category: _selectedCategory,
        composition: _compositionController.text.isEmpty
            ? null
            : _compositionController.text,
        hsnCode:
            _hsnCodeController.text.isEmpty ? null : _hsnCodeController.text,
        isPrescriptionRequired: _isPrescriptionRequired,
        packSize:
            _packSizeController.text.isEmpty ? null : _packSizeController.text,
        unit: _selectedUnit,
        location:
            _locationController.text.isEmpty ? null : _locationController.text,
        barcode:
            _barcodeController.text.isEmpty ? null : _barcodeController.text,
        isActive: _isActive,
      );

      if (widget.medicine == null) {
        await ref.read(medicineProviderProvider.notifier).addMedicine(medicine);
      } else {
        await ref.read(medicineProviderProvider.notifier).updateMedicine(medicine);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.medicine == null
                  ? 'Medicine added successfully'
                  : 'Medicine updated successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(medicineCategoriesProvider);
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.medicine == null ? 'Add Medicine' : 'Edit Medicine'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          children: [
            Text('Basic Information', style: theme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _nameController,
              labelText: 'Medicine Name',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter medicine name';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _manufacturerController,
              labelText: 'Manufacturer',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter manufacturer name';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppDropdown<String>(
              value: _selectedCategory,
              labelText: 'Category',
              items: categories
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _compositionController,
              labelText: 'Composition',
              maxLines: 2,
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Pricing Information', style: theme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _mrpController,
                    labelText: 'MRP',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid price';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: AppTextField(
                    controller: _purchasePriceController,
                    labelText: 'Purchase Price',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid price';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _sellingPriceController,
              labelText: 'Selling Price',
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter selling price';
                }
                if (double.tryParse(value) == null) {
                  return 'Invalid price';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Stock Information', style: theme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _currentStockController,
                    labelText: 'Current Stock',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Invalid number';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: AppDropdown<String>(
                    value: _selectedUnit,
                    labelText: 'Unit',
                    items: _units
                        .map((unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            ))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedUnit = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _minStockController,
              labelText: 'Minimum Stock Level',
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required';
                }
                if (int.tryParse(value) == null) {
                  return 'Invalid number';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Batch Information', style: theme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _batchNumberController,
              labelText: 'Batch Number',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter batch number';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing16),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Manufacture Date'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(_manufactureDate),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectDate(context, true),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Expiry Date'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(_expiryDate),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectDate(context, false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Additional Information', style: theme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _descriptionController,
              labelText: 'Description',
              maxLines: 3,
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _hsnCodeController,
              labelText: 'HSN Code',
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _packSizeController,
              labelText: 'Pack Size',
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _locationController,
              labelText: 'Storage Location',
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _barcodeController,
              labelText: 'Barcode',
            ),
            const SizedBox(height: AppTheme.spacing16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Prescription Required'),
              value: _isPrescriptionRequired,
              onChanged: (value) =>
                  setState(() => _isPrescriptionRequired = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: AppTheme.spacing24),
            AppButton(
              label:
                  widget.medicine == null ? 'Add Medicine' : 'Update Medicine',
              onPressed: _isProcessing ? null : _saveMedicine,
              isLoading: _isProcessing,
            ),
          ],
        ),
      ),
    );
  }
}